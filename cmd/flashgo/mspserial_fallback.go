//go:build netbsd || illumos || dragonfly

package main

import (
	"github.com/tarm/serial"
	"log"
)

func NewMSPSerial(name string) *MSPSerial {
	if name[2] == ':' && len(name) == 17 {
		bt := NewBT(name)
		return &MSPSerial{bt}
	} else {
		p, err := serial.OpenPort(&serial.Config{Name: name, Baud: 115200})
		if err != nil {
			log.Fatal(err)
		}
		return &MSPSerial{p}
	}
}

func (m *MSPSerial) MSPClose() {
	m.SerDev.Close()
}
