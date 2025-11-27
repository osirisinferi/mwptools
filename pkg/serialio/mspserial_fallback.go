//go:build netbsd || illumos || dragonfly

package serialio

import (
	"github.com/tarm/serial"
	"log"
)

type SerDev interface {
	Read(buf []byte) (int, error)
	Write(buf []byte) (int, error)
	Close() error
}

func NewMSPSerial(name string, baud int) (SerDev, error) {
	p, err := serial.OpenPort(&serial.Config{Name: name, Baud: baud})
	if err != nil {
		log.Fatal(err)
	}
	return p, err
}
