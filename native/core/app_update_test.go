package core

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"
)

func TestInstallIDConcurrentInitialization(t *testing.T) {
	dir := t.TempDir()
	engine := &nativeEngine{directory: dir}

	const workers = 16
	ids := make([]string, workers)
	errs := make([]error, workers)
	start := make(chan struct{})
	var wg sync.WaitGroup
	for i := 0; i < workers; i++ {
		wg.Add(1)
		go func(index int) {
			defer wg.Done()
			<-start
			ids[index], errs[index] = engine.installID()
		}(i)
	}
	close(start)
	wg.Wait()

	for i, err := range errs {
		if err != nil {
			t.Fatalf("worker %d returned error: %v", i, err)
		}
		if !nativeInstallIDPattern.MatchString(ids[i]) {
			t.Fatalf("worker %d returned invalid id %q", i, ids[i])
		}
		if ids[i] != ids[0] {
			t.Fatalf("worker %d returned id %q, want %q", i, ids[i], ids[0])
		}
	}

	raw, err := os.ReadFile(filepath.Join(dir, "install-id"))
	if err != nil {
		t.Fatalf("read install-id: %v", err)
	}
	if string(raw) != ids[0] {
		t.Fatalf("disk install-id = %q, want %q", string(raw), ids[0])
	}
}

func TestParseNativeVersion(t *testing.T) {
	cases := []struct {
		text         string
		requireBuild bool
		valid        bool
		version      nativeVersion
	}{
		{text: "2.0.5+117", requireBuild: true, valid: true, version: nativeVersion{major: 2, minor: 0, patch: 5, build: 117, hasBuild: true}},
		{text: "2.0.5", requireBuild: true, valid: false},
		{text: "v2.0.4", requireBuild: false, valid: true, version: nativeVersion{major: 2, minor: 0, patch: 4}},
		{text: "2.0.2", requireBuild: false, valid: true, version: nativeVersion{major: 2, minor: 0, patch: 2}},
		{text: "v2.0.5+118", requireBuild: false, valid: true, version: nativeVersion{major: 2, minor: 0, patch: 5, build: 118, hasBuild: true}},
		{text: "v2.0.5-118", requireBuild: false, valid: true, version: nativeVersion{major: 2, minor: 0, patch: 5, build: 118, hasBuild: true}},
		{text: "release-1", requireBuild: false, valid: false},
		{text: "", requireBuild: false, valid: false},
		{text: "2.0", requireBuild: false, valid: false},
	}
	for _, item := range cases {
		version, valid := parseNativeVersion(item.text, nativeTagPattern, item.requireBuild)
		if valid != item.valid {
			t.Errorf("parseNativeVersion(%q, requireBuild=%v) valid = %v, want %v", item.text, item.requireBuild, valid, item.valid)
			continue
		}
		if valid && version != item.version {
			t.Errorf("parseNativeVersion(%q) = %+v, want %+v", item.text, version, item.version)
		}
	}
}

func TestNativeVersionNewer(t *testing.T) {
	current, valid := parseNativeVersion("2.0.5+117", nativeTagPattern, true)
	if !valid {
		t.Fatal("应用版本号解析失败")
	}
	cases := []struct {
		tag  string
		want bool
	}{
		{"v2.0.4", false},
		{"v2.0.5", false},
		{"v2.0.5+117", false},
		{"v2.0.5+118", true},
		{"v2.0.6", true},
		{"v2.1.0", true},
		{"v3.0.0", true},
		{"v2.0.4+999", false},
	}
	for _, item := range cases {
		tag, valid := parseNativeVersion(item.tag, nativeTagPattern, false)
		if !valid {
			t.Fatalf("标签 %q 解析失败", item.tag)
		}
		if got := nativeVersionNewer(tag, current); got != item.want {
			t.Errorf("nativeVersionNewer(%q) = %v, want %v", item.tag, got, item.want)
		}
	}
}

func TestNativeRepoSlug(t *testing.T) {
	slug, err := nativeRepoSlug()
	if err != nil {
		t.Fatalf("nativeRepoSlug: %v", err)
	}
	parts := strings.Split(slug, "/")
	if len(parts) != 2 || parts[0] == "" || parts[1] == "" {
		t.Fatalf("nativeRepoSlug 返回 %q，不是合法的仓库路径", slug)
	}
}

func TestNativeReleaseDownloadURL(t *testing.T) {
	originalProject := nativeProjectURL
	t.Cleanup(func() { nativeProjectURL = originalProject })
	nativeProjectURL = "https://github.com/Xanerix/guoapp"

	cases := []struct {
		goos, goarch string
		portable     bool
		want         string
	}{
		{"android", "arm64", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-arm64-v8a.apk"},
		{"android", "arm", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-armeabi-v7a.apk"},
		{"android", "amd64", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-x86_64.apk"},
		{"windows", "amd64", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-windows-x64-setup.exe"},
		{"windows", "amd64", true, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-windows-x64.zip"},
		{"darwin", "arm64", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-macos-universal.dmg"},
		{"ios", "arm64", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-ios-unsigned.ipa"},
		{"linux", "amd64", false, "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-linux-x86_64.AppImage"},
		{"linux", "arm64", false, ""},
	}
	releaseURL := "https://github.com/Xanerix/guoapp/releases/tag/app-v2.0.7-120"
	for _, tc := range cases {
		got := nativeReleaseDownloadURL("2.0.7+120", releaseURL, tc.goos, tc.goarch, tc.portable)
		if got != tc.want {
			t.Fatalf("nativeReleaseDownloadURL(%s/%s, portable=%v) = %q, want %q", tc.goos, tc.goarch, tc.portable, got, tc.want)
		}
	}
}

func TestResolveUpdateDownloadSelectsHealthyMirror(t *testing.T) {
	originalProject := nativeProjectURL
	originalMirrors := releaseMirrorPrefixes
	t.Cleanup(func() {
		nativeProjectURL = originalProject
		releaseMirrorPrefixes = originalMirrors
	})
	nativeProjectURL = "https://github.com/Xanerix/guoapp"

	htmlMirror := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("<html>blocked</html>"))
	}))
	defer htmlMirror.Close()

	slowMirror := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		select {
		case <-r.Context().Done():
			return
		case <-time.After(300 * time.Millisecond):
		}
		w.Header().Set("Content-Type", "application/octet-stream")
		w.WriteHeader(http.StatusPartialContent)
	}))
	defer slowMirror.Close()

	fastMirror := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("Range") != "bytes=0-0" {
			w.WriteHeader(http.StatusBadRequest)
			return
		}
		w.Header().Set("Content-Type", "application/vnd.android.package-archive")
		w.WriteHeader(http.StatusPartialContent)
		_, _ = w.Write([]byte("P"))
	}))
	defer fastMirror.Close()

	releaseMirrorPrefixes = []string{htmlMirror.URL + "/", slowMirror.URL + "/", fastMirror.URL + "/"}
	engine := &nativeEngine{downloader: &Downloader{client: fastMirror.Client()}}
	direct := "https://github.com/Xanerix/guoapp/releases/download/app-v2.0.7-120/guoapp-2.0.7%2B120-arm64-v8a.apk"

	resolved, err := engine.resolveUpdateDownload(context.Background(), direct)
	if err != nil {
		t.Fatalf("resolveUpdateDownload failed: %v", err)
	}
	want := fastMirror.URL + "/" + direct
	if resolved != want {
		t.Fatalf("resolved = %q, want %q", resolved, want)
	}
}

func TestResolveUpdateDownloadRejectsForeignURL(t *testing.T) {
	originalProject := nativeProjectURL
	t.Cleanup(func() { nativeProjectURL = originalProject })
	nativeProjectURL = "https://github.com/Xanerix/guoapp"

	engine := &nativeEngine{downloader: &Downloader{client: http.DefaultClient}}
	_, err := engine.resolveUpdateDownload(context.Background(), "https://evil.example/releases/download/a/b.apk")
	if err == nil || !strings.Contains(err.Error(), "不属于本项目") {
		t.Fatalf("expected foreign URL rejection, got: %v", err)
	}
}
