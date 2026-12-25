package junkfile

import (
	"context"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
	"time"
)

// TestVimOpen runs testdata/open.vim in Vim ($GODA_VIM, or "vim" in $PATH)
// and Neovim ($GODA_NVIM, "nvim").
func TestVimOpen(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("the vim of the runner is that of Git for Windows")
	}
	root, err := filepath.Abs(filepath.Join("..", "..", ".."))
	if err != nil {
		t.Fatal(err)
	}
	for _, ed := range []struct {
		env, name, feature string
		args               []string
	}{
		{"GODA_VIM", "vim", "+eval", []string{"-N", "-u", "NONE", "-i", "NONE", "--not-a-term"}},
		{"GODA_NVIM", "nvim", "NVIM", []string{"--headless", "--clean"}},
	} {
		t.Run(ed.name, func(t *testing.T) {
			bin := os.Getenv(ed.env)
			if bin == "" {
				bin = ed.name
			}
			if out, err := exec.Command(bin, "--version").Output(); err != nil || !strings.Contains(string(out), ed.feature) {
				t.Skipf("no %s", ed.name)
			}
			result := filepath.Join(t.TempDir(), "result")
			ctx, cancel := context.WithTimeout(t.Context(), 30*time.Second)
			defer cancel()
			cmd := exec.CommandContext(ctx, bin, append(ed.args, "-S", filepath.Join("testdata", "open.vim"))...)
			cmd.Env = append(os.Environ(), "JUNKFILE_ROOT="+root, "JUNKFILE_RESULT="+result)
			out, err := cmd.CombinedOutput()
			got, readErr := os.ReadFile(result)
			if readErr != nil {
				t.Fatalf("no result: %v %v\n%s", err, readErr, out)
			}
			if s := strings.TrimSpace(string(got)); s != "ok" {
				t.Error(s)
			}
		})
	}
}
