#!/bin/bash
# Print the Homebrew formula for mkasa/homebrew-tap (Formula/asc.rb).
# Usage: scripts/homebrew-formula.sh <tag> <SHA256SUMS file>
set -euo pipefail

tag="$1"
sums="$2"
base="https://github.com/mkasa/asc/releases/download/${tag}"

sha() {
  local s
  s="$(awk -v f="$1" '$2 == f || $2 == "*" f { print $1 }' "$sums")"
  if [ -z "$s" ]; then
    echo "error: no checksum for $1 in $sums" >&2
    exit 1
  fi
  echo "$s"
}

sha_darwin_arm64="$(sha asc-darwin-arm64.tar.gz)"
sha_darwin_amd64="$(sha asc-darwin-amd64.tar.gz)"
sha_linux_arm64="$(sha asc-linux-arm64.tar.gz)"
sha_linux_amd64="$(sha asc-linux-amd64.tar.gz)"

cat <<RUBY
class Asc < Formula
  desc "AI shell chat tool that streams replies through glow"
  homepage "https://github.com/mkasa/asc"
  version "${tag#v}"
  license "MIT"

  on_macos do
    on_arm do
      url "${base}/asc-darwin-arm64.tar.gz"
      sha256 "${sha_darwin_arm64}"
    end
    on_intel do
      url "${base}/asc-darwin-amd64.tar.gz"
      sha256 "${sha_darwin_amd64}"
    end
  end

  on_linux do
    on_arm do
      url "${base}/asc-linux-arm64.tar.gz"
      sha256 "${sha_linux_arm64}"
    end
    on_intel do
      url "${base}/asc-linux-amd64.tar.gz"
      sha256 "${sha_linux_amd64}"
    end
  end

  def install
    bin.install "asc"
  end

  test do
    assert_match "ASC version #{version}", shell_output("#{bin}/asc version")
  end
end
RUBY
