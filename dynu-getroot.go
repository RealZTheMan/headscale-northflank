package main

import (
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"
)

func main() {
	token := strings.TrimSpace(os.Getenv("DYNU_API_TOKEN"))
	hostname := strings.TrimSpace(os.Getenv("HEADSCALE_TLS_HOSTNAME"))
	if token == "" || hostname == "" {
		fmt.Fprintln(os.Stderr, "DYNU_API_TOKEN and HEADSCALE_TLS_HOSTNAME are required")
		os.Exit(2)
	}

	endpoint := "https://api.dynu.com/v2/dns/getroot/" + url.PathEscape(hostname)
	req, err := http.NewRequest(http.MethodGet, endpoint, nil)
	if err != nil {
		fmt.Fprintln(os.Stderr, "could not create Dynu API request:", err)
		os.Exit(1)
	}
	req.Header.Set("accept", "application/json")
	req.Header.Set("API-Key", token)

	client := &http.Client{Timeout: 15 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Dynu API request failed:", err)
		os.Exit(1)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		fmt.Fprintf(os.Stderr, "Dynu API returned HTTP %s; check the API token and hostname\n", resp.Status)
		os.Exit(1)
	}

	var result struct {
		StatusCode int    `json:"statusCode"`
		DomainName string `json:"domainName"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&result); err != nil {
		fmt.Fprintln(os.Stderr, "could not decode Dynu API response:", err)
		os.Exit(1)
	}
	if result.StatusCode != 200 || strings.TrimSpace(result.DomainName) == "" {
		fmt.Fprintf(os.Stderr, "Dynu API did not return a root domain (statusCode=%d)\n", result.StatusCode)
		os.Exit(1)
	}

	fmt.Println(strings.TrimSpace(result.DomainName))
}
