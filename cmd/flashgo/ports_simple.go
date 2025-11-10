//go:build freebsd || darwin || openbsd || netbsd

package main

import (
	"fmt"
	"os"
)

func Enumerate_ports() string {
	for j := 0; j < 10; j++ {
		name := fmt.Sprintf("/dev/cuaU%d", j)
		if _, serr := os.Stat(name); serr == nil {
			return name
		}
	}
	return ""
}
