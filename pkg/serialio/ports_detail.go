//go:build !freebsd && !darwin && !openbsd && !netbsd && !illumos && !dragonfly

package serialio

import (
	"go.bug.st/serial/enumerator"
	"log"
)

func Enumerate_ports() string {
	ports, err := enumerator.GetDetailedPortsList()
	if err != nil {
		log.Fatal(err)
	}
	for _, port := range ports {
		if port.Name != "" {
			if port.IsUSB {
				if port.VID == "0483" && port.PID == "5740" {
					return port.Name
				}
			}
		}
	}
	return ""
}

func Enumerate_all() ([]string, error) {
	sdevs := []string{}
	ports, err := enumerator.GetDetailedPortsList()
	for _, port := range ports {
		if port.Name != "" {
			if port.IsUSB {
				if port.VID == "0483" && port.PID == "5740" {
					sdevs = append(sdevs, port.Name)
				}
			}
		}
	}
	return sdevs, err
}
