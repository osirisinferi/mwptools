//go:build freebsd || darwin || openbsd || netbsd || illumos || dragonfly

package serialio

import (
	"fmt"
	"os"
	"runtime"
	"strings"
)

func Enumerate_ports() string {
	if runtime.GOOS != "darwin" {
		for j := 0; j < 10; j++ {
			name := fmt.Sprintf("/dev/cuaU%d", j)
			if _, serr := os.Stat(name); serr == nil {
				return name
			}
		}
	} else {
		c, err := os.ReadDir("/dev")
		if err == nil {
			for _, entry := range c {
				if !entry.IsDir() {
					if strings.Contains(entry.Name(), "cu.usb") {
						return strings.Join([]string{"/dev", entry.Name()}, "/")
					}
				}
			}
		}
	}
	return ""
}
