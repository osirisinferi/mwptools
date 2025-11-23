//go:build linux || windows || freebsd || openbsd || darwin

package main

import (
	"go.bug.st/serial"
	"log"
)

type MSPSerial struct {
	SerDev
}

func NewMSPSerial(name string, baud int) (*MSPSerial, error) {
	mode := &serial.Mode{
		BaudRate: baud,
	}

	p, err := serial.Open(name, mode)
	if err != nil {
		log.Fatal(err)
	}
	return &MSPSerial{p}, err
}

func (m *MSPSerial) MSPClose() {
	m.SerDev.Close()
}
