package main

import (
	"context"
	"crypto/rand"
	"crypto/rsa"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"fmt"
	"log/slog"
	"math/big"
	"net"
	"net/http"
	"os"
	"os/signal"
	"regexp"
	"slices"
	"time"

	"github.com/spf13/cobra"
	"golang.org/x/crypto/acme/autocert"
)

type RootCmd struct {
	Command      *cobra.Command
	HTTPAddress  string
	HTTPSAddress string
	Host         string
	Address      []string
	Path         string
}

func NewRootCmd(ctx context.Context) *RootCmd {
	cmd := &RootCmd{
		Command: &cobra.Command{
			Use:   "chatu-server [flags]",
			Short: "CHATU server",
			Long:  "CHATU server",
		},
	}

	cmd.Command.PersistentPreRun = func(_ *cobra.Command, _ []string) {
		if len(cmd.Path) == 0 {
			pwd, err := os.Getwd()
			if err != nil {
				panic(err)
			}

			cmd.Path = pwd
		}

		re := regexp.MustCompile(`(?P<scheme>https?://)?(?P<host>[^:]+)(?P<port>:[0-9]+)?`)

		for address := range slices.Values(cmd.Address) {
			match := re.FindStringSubmatch(address)

			if len(match) == 0 {
				continue
			}

			result := make(map[string]string)
			for i, name := range re.SubexpNames() {
				if i > 0 && i <= len(match) {
					result[name] = match[i]
				}
			}

			if result["scheme"] == "https://" {
				if len(result["port"]) == 0 {
					result["port"] = ":443"
				}

				cmd.HTTPSAddress = result["host"] + result["port"]
				cmd.Host = result["host"]
			} else {
				if len(result["port"]) == 0 {
					result["port"] = ":80"
				}

				cmd.HTTPAddress = result["host"] + result["port"]
			}
		}
	}

	cmd.Command.RunE = func(_ *cobra.Command, _ []string) error {
		fs := http.FileServer(http.Dir(cmd.Path))

		http.Handle("/", loggingMiddleware(fs))

		httpServer := &http.Server{
			Addr: cmd.HTTPAddress,
		}

		m := &autocert.Manager{}

		if len(cmd.HTTPSAddress) > 0 {
			tlsConfig := &tls.Config{}

			if IsPublicHost(cmd.Host) {
				m = &autocert.Manager{
					Cache:      autocert.DirCache("certs"),
					Prompt:     autocert.AcceptTOS,
					HostPolicy: autocert.HostWhitelist(cmd.Host),
				}

				tlsConfig = &tls.Config{
					GetCertificate: m.GetCertificate,
				}

				httpServer.Handler = m.HTTPHandler(nil)
			} else {
				tlsCert, err := GenerateSelfSignedCertificate(cmd.Host)
				if err != nil {
					log.Error("Failed to generate self-signed certificate", "err", err)
				}

				tlsConfig = &tls.Config{
					Certificates: []tls.Certificate{*tlsCert},
					MinVersion:   tls.VersionTLS12,
				}

				httpServer.Handler = http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
					target := "https://" + cmd.HTTPSAddress + r.URL.RequestURI()
					http.Redirect(w, r, target, http.StatusMovedPermanently)
				})
			}

			server := &http.Server{
				Addr:      cmd.HTTPSAddress,
				TLSConfig: tlsConfig,
			}

			go func() {
				log.Info("HTTPS server listening", "address", cmd.HTTPSAddress)

				if err := server.ListenAndServeTLS("", ""); err != nil {
					log.Error("failed to listen", "err", err)
				}
			}()
		}

		if len(cmd.HTTPAddress) > 0 {
			go func() {
				log.Info("HTTP server listening", "address", cmd.HTTPAddress)

				if err := httpServer.ListenAndServe(); err != nil && err != http.ErrServerClosed {
					log.Error("failed to listen", "err", err)
				}
			}()
		}

		<-ctx.Done()

		shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()

		if err := httpServer.Shutdown(shutdownCtx); err != nil {
			log.Error("failed to shutdown server", "err", err)
		}

		return nil
	}

	return cmd.initFlags().initCommands(ctx)
}

func (cmd *RootCmd) initFlags() *RootCmd {
	cmd.Command.Flags().StringSliceVarP(&cmd.Address, "address", "a", []string{"localhost:8080"}, "address to listen on")
	cmd.Command.Flags().StringVarP(&cmd.Path, "path", "p", "", "path to files to serve (default $PWD)")

	return cmd
}

func (cmd *RootCmd) initCommands(ctx context.Context) *RootCmd {
	return cmd
}

func main() {
	ctx, cancel := signal.NotifyContext(context.Background(), os.Interrupt)
	defer cancel()

	cobra.CheckErr(NewRootCmd(ctx).Command.Execute())
}

var log *slog.Logger

func init() {
	handler := slog.NewJSONHandler(os.Stdout, nil)
	log = slog.New(handler)
	slog.SetDefault(log)
}

type loggingResponseWriter struct {
	http.ResponseWriter
	statusCode int
}

func (lrw *loggingResponseWriter) WriteHeader(code int) {
	lrw.statusCode = code
	lrw.ResponseWriter.WriteHeader(code)
}

func loggingMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ip, _, _ := net.SplitHostPort(r.RemoteAddr)

		lrw := &loggingResponseWriter{ResponseWriter: w, statusCode: http.StatusOK}
		next.ServeHTTP(lrw, r)

		log.Info("request",
			"method", r.Method,
			"path", r.URL.Path,
			"ip", ip,
			"params", r.URL.Query(),
			"status", lrw.statusCode,
		)
	})
}

func IsPublicHost(hostname string) bool {
	if hostname == "localhost" || hostname == "127.0.0.1" || hostname == "0.0.0.0" {
		return false
	}

	ip := net.ParseIP(hostname)
	if ip != nil {
		return !ip.IsLoopback() && !ip.IsPrivate()
	}

	_, err := net.LookupIP(hostname)
	if err != nil {
		return false
	}

	return true
}

func GenerateSelfSignedCertificate(hostname string) (*tls.Certificate, error) {
	privateKey, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		return nil, fmt.Errorf("failed to generate private key: %v", err)
	}

	template := &x509.Certificate{
		SerialNumber: new(big.Int).SetInt64(1),
		Subject: pkix.Name{
			Organization: []string{"Self-Signed Certificate"},
			CommonName:   hostname,
		},
		NotBefore:             time.Now(),
		NotAfter:              time.Now().AddDate(1, 0, 0), // Valid for 1 year
		IsCA:                  true,
		ExtKeyUsage:           []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
		KeyUsage:              x509.KeyUsageDigitalSignature | x509.KeyUsageCertSign,
		DNSNames:              []string{hostname},
		BasicConstraintsValid: true,
	}

	certBytes, err := x509.CreateCertificate(rand.Reader, template, template, &privateKey.PublicKey, privateKey)
	if err != nil {
		return nil, fmt.Errorf("failed to create certificate: %v", err)
	}

	certPEMBlock := pem.EncodeToMemory(&pem.Block{
		Type:  "CERTIFICATE",
		Bytes: certBytes,
	})

	keyPEMBlock := pem.EncodeToMemory(&pem.Block{
		Type:  "RSA PRIVATE KEY",
		Bytes: x509.MarshalPKCS1PrivateKey(privateKey),
	})

	cert, err := tls.X509KeyPair(certPEMBlock, keyPEMBlock)
	if err != nil {
		return nil, fmt.Errorf("failed to create certificate: %v", err)
	}

	return &cert, nil
}
