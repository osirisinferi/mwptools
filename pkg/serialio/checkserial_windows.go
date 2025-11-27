//go:build windows

package serialio

import (
	"strconv"
	"strings"
)

func check_serial(name string) string {
	var dname string
	dname = name
	if strings.HasPrefix(strings.ToUpper(name), "COM") {
		no, err := strconv.Atoi(name[3:])
		if err == nil && no > 0 && no < 999 {
			dname = "\\\\.\\" + name
		}
	}
	return dname
}
