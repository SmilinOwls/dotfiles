mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# Tiến trình nào đang nghe cổng: port 8080
port() { lsof -nP -iTCP:"${1:?Dùng: port <cổng>}" -sTCP:LISTEN; }

# Xem chứng chỉ TLS: certinfo example.com [443]
certinfo() {
  local host=${1:?Dùng: certinfo <host> [cổng]}
  openssl s_client -servername "$host" -connect "$host:${2:-443}" </dev/null 2>/dev/null |
    openssl x509 -noout -subject -issuer -dates
}

# Giải mã JWT ở local (không xác minh chữ ký): pbpaste | jwtd
jwtd() { jq -R 'split(".")[0:2] | map(gsub("-";"+") | gsub("_";"/") | @base64d | fromjson)'; }

# --- Kubernetes
_kpod() { kubectl get pods --no-headers -o custom-columns=:metadata.name | fzf --prompt='pod> '; }

# Mở shell trong pod: kex [pod]
kex() {
  local pod=${1:-$(_kpod)}
  [[ -n $pod ]] && kubectl exec -it "$pod" -- sh -c 'command -v bash >/dev/null && exec bash || exec sh'
}

# Theo dõi log của pod: klog [pod]
klog() {
  local pod=${1:-$(_kpod)}
  [[ -n $pod ]] && kubectl logs -f --tail=200 --all-containers "$pod"
}

# In secret đã giải mã ra màn hình: ksecret <tên>
ksecret() {
  kubectl get secret "${1:?Dùng: ksecret <tên>}" \
    -o go-template='{{range $k, $v := .data}}{{$k}}={{$v | base64decode}}{{"\n"}}{{end}}'
}

# Pod tạm có sẵn công cụ mạng, tự xoá khi thoát
knet() { kubectl run "netshoot-$RANDOM" --rm -it --restart=Never --image=nicolaka/netshoot -- bash; }

# --- AWS
# Chọn profile: awsp [tên]; bỏ chọn: awsp -
awsp() {
  if [[ $1 == - ]]; then unset AWS_PROFILE; return; fi
  local p=${1:-$(aws configure list-profiles | fzf --prompt='aws> ')}
  [[ -n $p ]] && export AWS_PROFILE=$p
}
alias awsl='aws sso login' awsw='aws sts get-caller-identity'
