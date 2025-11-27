//go:build freebsd || darwin || openbsd || netbsd || illumos || dragonfly

package serialio

import (
	"errors"
	"os"
	"runtime"
	"strings"
)

func get_template() string {
	template := ""
	switch runtime.GOOS {
	case "darwin":
		template = "cu.usb"
	case "freebsd", "openbsd", "illumos":
		template = "cuaU"
	case "netbsd":
		template = "dtyU"
	}
	return template

}

func Enumerate_ports() string {
	template := get_template()
	if template != "" {
		c, err := os.ReadDir("/dev")
		if err == nil {
			for _, entry := range c {
				if !entry.IsDir() {
					if strings.Contains(entry.Name(), template) {
						return strings.Join([]string{"/dev", entry.Name()}, "/")
					}
				}
			}
		}
	}
	return ""
}

func Enumerate_all() ([]string, error) {
	sdevs := []string{}
	template := get_template()
	if template != "" {
		c, err := os.ReadDir("/dev")
		if err == nil {
			for _, entry := range c {
				if !entry.IsDir() {
					if strings.Contains(entry.Name(), template) {
						sdevs = append(sdevs, strings.Join([]string{"/dev", entry.Name()}, "/"))
					}
				}
			}
		}
		return sdevs, err
	}
	return sdevs, errors.New("Unsupported OS")
}
