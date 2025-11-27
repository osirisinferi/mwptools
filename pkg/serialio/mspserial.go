//go:build linux || windows || freebsd || openbsd || darwin

package serialio

import (
	"go.bug.st/serial"
	"log"
)

type SerDev interface {
	Read(buf []byte) (int, error)
	Write(buf []byte) (int, error)
	Close() error
}

func NewMSPSerial(name string, baud int) (SerDev, error) {
	mode := &serial.Mode{
		BaudRate: baud,
	}

	dname := check_serial(name)

	p, err := serial.Open(dname, mode)
	if err != nil {
		log.Fatal(err)
	}
	return p, err
}
