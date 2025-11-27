//go:build !windows

package serialio

func check_serial(name string) string {
	return name
}
