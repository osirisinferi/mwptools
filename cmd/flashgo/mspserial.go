//go:build linux || windows || freebsd || openbsd || darwin

package main

import (
	"go.bug.st/serial"
	"log"
)

func NewMSPSerial(name string) *MSPSerial {
	mode := &serial.Mode{
		BaudRate: 115200,
	}

	if name[2] == ':' && len(name) == 17 {
		bt := NewBT(name)
		return &MSPSerial{bt}
	} else {
		p, err := serial.Open(name, mode)
		if err != nil {
			log.Fatal(err)
		}
		return &MSPSerial{p}
	}
}

func (m *MSPSerial) MSPClose() {
	m.SerDev.Close()
}
