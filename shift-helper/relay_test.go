package main

import (
	"testing"
	"time"
)

func TestShift(t *testing.T) {
	var r relay
	for _, c := range []struct {
		ms     int
		window uintptr
		held   bool
		key    int
	}{
		{0, 0, true, 0}, {10, 1, false, 0}, {20, 1, true, heldKey}, {30, 1, true, 0},
		{270, 1, true, heldKey}, {280, 1, false, releasedKey}, {290, 1, false, 0},
		{300, 1, true, heldKey}, {310, 0, true, 0}, {320, 0, false, 0}, {330, 1, false, 0},
		{340, 1, true, heldKey}, {350, 2, true, heldKey}, {360, 2, false, releasedKey},
	} {
		if got := r.update(time.UnixMilli(int64(c.ms)), c.window, c.held); got != c.key {
			t.Errorf("%+v got %d", c, got)
		}
	}
}
func TestTargets(t *testing.T) {
	for _, name := range []string{"TS4_x64.exe", "TS4_DX9_x64.exe", "TS4.exe"} {
		if !isGame(name) {
			t.Error(name)
		}
	}
	for _, name := range []string{"", "TS4_x64.exe.bak", "notTS4.exe", "explorer.exe"} {
		if isGame(name) {
			t.Error(name)
		}
	}
}
