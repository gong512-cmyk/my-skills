#!/usr/bin/env bash
set -euo pipefail

MODEL="${GPT_IMAGE_2_MODEL:-gpt-image-2}"
URL="${GPT_IMAGE_2_URL:-https://4sapi.com/v1/images/generations}"
SIZE="${GPT_IMAGE_2_SIZE:-}"
N="1"
OUT_DIR="."
PROMPT=""
EXTRA_JSON="{}"
QUALITY="${GPT_IMAGE_2_QUALITY:-}"
BACKGROUND="${GPT_IMAGE_2_BACKGROUND:-}"
RESPONSE_FORMAT="${GPT_IMAGE_2_RESPONSE_FORMAT:-}"
STREAM="${GPT_IMAGE_2_STREAM:-false}"
INSTRUCTIONS="${GPT_IMAGE_2_INSTRUCTIONS:-}"
OUTPUT_FORMAT="${GPT_IMAGE_2_OUTPUT_FORMAT:-}"
OUTPUT_COMPRESSION="${GPT_IMAGE_2_OUTPUT_COMPRESSION:-}"
PARTIAL_IMAGES="${GPT_IMAGE_2_PARTIAL_IMAGES:-}"
MODERATION="${GPT_IMAGE_2_MODERATION:-}"
AUTH_SCHEME="${GPT_IMAGE_2_AUTH_SCHEME:-raw}"

usage() {
  cat <<'USAGE'
Usage: generate-image.sh --prompt <text> [options]

Options:
  --prompt <text>       Image prompt. Required.
  --out-dir <dir>       Output directory. Default: current directory.
  --size <size>         Image size. Optional: 1024x1024, 1536x1024, 1024x1536,
                        2048x2048, 2048x1152, 3840x2160, 2160x3840.
                        Do not pass "auto" explicitly.
  --n <number>          Number of images. Default: 1.
  --model <id>          Model id. Default: gpt-image-2.
  --quality <value>     Optional: low, medium, high, auto.
  --background <value>  Optional: auto, opaque. "transparent" is not supported.
  --response-format     Optional: b64_json, url.
  --stream <bool>       Optional: true to request SSE stream; output saved as .sse.
  --instructions <text> Optional system-style guidance.
  --output-format       Optional: png, jpeg, webp.
  --output-compression  Optional: jpeg/webp compression 0..100.
  --partial-images <n>  Optional: stream-only partial image count.
  --moderation <value>  Optional: auto, low.
  --auth-scheme <mode>  Optional: raw (default) or bearer.
  --url <endpoint>      Generation endpoint.
  --extra-json <json>   Extra JSON object merged into the request.
  -h, --help            Show help.

Environment:
  GPT_IMAGE_2_API_KEY   Preferred API key variable.
  FOUR_SAPI_API_KEY     Fallback API key variable.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prompt)
      PROMPT="${2:-}"
      shift 2
      ;;
    --out-dir)
      OUT_DIR="${2:-}"
      shift 2
      ;;
    --size)
      SIZE="${2:-}"
      shift 2
      ;;
    --n)
      N="${2:-}"
      shift 2
      ;;
    --quality)
      QUALITY="${2:-}"
      shift 2
      ;;
    --background)
      BACKGROUND="${2:-}"
      shift 2
      ;;
    --response-format)
      RESPONSE_FORMAT="${2:-}"
      shift 2
      ;;
    --stream)
      STREAM="${2:-}"
      shift 2
      ;;
    --instructions)
      INSTRUCTIONS="${2:-}"
      shift 2
      ;;
    --output-format)
      OUTPUT_FORMAT="${2:-}"
      shift 2
      ;;
    --output-compression)
      OUTPUT_COMPRESSION="${2:-}"
      shift 2
      ;;
    --partial-images)
      PARTIAL_IMAGES="${2:-}"
      shift 2
      ;;
    --moderation)
      MODERATION="${2:-}"
      shift 2
      ;;
    --auth-scheme)
      AUTH_SCHEME="${2:-}"
      shift 2
      ;;
    --model)
      MODEL="${2:-}"
      shift 2
      ;;
    --url)
      URL="${2:-}"
      shift 2
      ;;
    --extra-json)
      EXTRA_JSON="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$PROMPT" ]]; then
  echo "Error: --prompt is required." >&2
  usage >&2
  exit 2
fi

API_KEY="${GPT_IMAGE_2_API_KEY:-${FOUR_SAPI_API_KEY:-}}"
if [[ -z "$API_KEY" ]]; then
  echo "Error: set GPT_IMAGE_2_API_KEY or FOUR_SAPI_API_KEY before generating images." >&2
  exit 1
fi

if ! jq -e . >/dev/null 2>&1 <<<"$EXTRA_JSON"; then
  echo "Error: --extra-json must be a valid JSON object." >&2
  exit 2
fi

if ! [[ "$N" =~ ^[0-9]+$ ]] || (( N < 1 || N > 10 )); then
  echo "Error: --n must be an integer between 1 and 10." >&2
  exit 2
fi

if [[ -n "$QUALITY" ]] && ! [[ "$QUALITY" =~ ^(low|medium|high|auto)$ ]]; then
  echo "Error: --quality must be one of low, medium, high, auto." >&2
  exit 2
fi

if [[ -n "$BACKGROUND" ]] && ! [[ "$BACKGROUND" =~ ^(auto|opaque)$ ]]; then
  echo "Error: --background must be auto or opaque." >&2
  exit 2
fi

if [[ -n "$RESPONSE_FORMAT" ]] && ! [[ "$RESPONSE_FORMAT" =~ ^(b64_json|url)$ ]]; then
  echo "Error: --response-format must be b64_json or url." >&2
  exit 2
fi

if [[ -n "$SIZE" ]] && [[ "$SIZE" == "auto" ]]; then
  echo "Error: do not pass --size auto. Omit --size to use model default." >&2
  exit 2
fi

if [[ -n "$SIZE" ]] && ! [[ "$SIZE" =~ ^(1024x1024|1536x1024|1024x1536|2048x2048|2048x1152|3840x2160|2160x3840)$ ]]; then
  echo "Error: unsupported --size value." >&2
  exit 2
fi

if [[ -n "$OUTPUT_FORMAT" ]] && ! [[ "$OUTPUT_FORMAT" =~ ^(png|jpeg|webp)$ ]]; then
  echo "Error: --output-format must be png, jpeg, or webp." >&2
  exit 2
fi

if [[ -n "$OUTPUT_COMPRESSION" ]] && ( ! [[ "$OUTPUT_COMPRESSION" =~ ^[0-9]+$ ]] || (( OUTPUT_COMPRESSION < 0 || OUTPUT_COMPRESSION > 100 )) ); then
  echo "Error: --output-compression must be an integer between 0 and 100." >&2
  exit 2
fi

if [[ -n "$MODERATION" ]] && ! [[ "$MODERATION" =~ ^(auto|low)$ ]]; then
  echo "Error: --moderation must be auto or low." >&2
  exit 2
fi

if [[ -n "$PARTIAL_IMAGES" ]] && ! [[ "$PARTIAL_IMAGES" =~ ^[0-9]+$ ]]; then
  echo "Error: --partial-images must be an integer." >&2
  exit 2
fi

if ! [[ "$STREAM" =~ ^(true|false)$ ]]; then
  echo "Error: --stream must be true or false." >&2
  exit 2
fi

if ! [[ "$AUTH_SCHEME" =~ ^(raw|bearer)$ ]]; then
  echo "Error: --auth-scheme must be raw or bearer." >&2
  exit 2
fi

mkdir -p "$OUT_DIR"

PAYLOAD=$(jq -n \
  --arg model "$MODEL" \
  --arg prompt "$PROMPT" \
  --arg size "$SIZE" \
  --arg quality "$QUALITY" \
  --arg background "$BACKGROUND" \
  --arg response_format "$RESPONSE_FORMAT" \
  --argjson stream "$STREAM" \
  --arg instructions "$INSTRUCTIONS" \
  --arg output_format "$OUTPUT_FORMAT" \
  --arg output_compression "$OUTPUT_COMPRESSION" \
  --arg partial_images "$PARTIAL_IMAGES" \
  --arg moderation "$MODERATION" \
  --argjson n "$N" \
  --argjson extra "$EXTRA_JSON" \
  '{model:$model,prompt:$prompt,n:$n}
   + (if $size == "" then {} else {size:$size} end)
   + (if $quality == "" then {} else {quality:$quality} end)
   + (if $background == "" then {} else {background:$background} end)
   + (if $response_format == "" then {} else {response_format:$response_format} end)
   + (if $stream then {stream:true} else {} end)
   + (if $instructions == "" then {} else {instructions:$instructions} end)
   + (if $output_format == "" then {} else {output_format:$output_format} end)
   + (if $output_compression == "" then {} else {output_compression:($output_compression|tonumber)} end)
   + (if $partial_images == "" then {} else {partial_images:($partial_images|tonumber)} end)
   + (if $moderation == "" then {} else {moderation:$moderation} end)
   + $extra')

AUTH_HEADER_VALUE="$API_KEY"
if [[ "$AUTH_SCHEME" == "bearer" ]]; then
  AUTH_HEADER_VALUE="Bearer $API_KEY"
elif [[ "$API_KEY" =~ ^[Bb]earer[[:space:]]+ ]]; then
  AUTH_HEADER_VALUE="$API_KEY"
fi

print_http_hint_zh() {
  case "$1" in
    400)
      echo "诊断建议(400): 请求格式错误。检查参数是否合法（如 size/quality 枚举、JSON 结构、模型参数兼容性）。" >&2
      ;;
    401)
      echo "诊断建议(401): API Key 无效或已过期。请检查 GPT_IMAGE_2_API_KEY/FOUR_SAPI_API_KEY 是否正确。" >&2
      ;;
    403)
      echo "诊断建议(403): 权限或分组额度问题。请检查令牌权限、分组可用性和限额配置。" >&2
      ;;
    404)
      echo "诊断建议(404): 端点不存在。请检查 Base URL 与路径是否正确（通常应为 /v1/images/generations）。" >&2
      ;;
    405)
      echo "诊断建议(405): 请求方法不被允许。请确认使用 POST。" >&2
      ;;
    413)
      echo "诊断建议(413): 请求体过大。请缩短 prompt 或减少附加字段。" >&2
      ;;
    429)
      echo "诊断建议(429): 触发限流或上游拥塞。建议稍后重试、降低并发、减少频率。" >&2
      ;;
    500)
      echo "诊断建议(500): 服务端内部错误。通常不是请求方问题，建议稍后重试。" >&2
      ;;
    503)
      echo "诊断建议(503): 服务不可用或当前分组无可用渠道。可稍后重试并检查分组模型可用性。" >&2
      ;;
    504)
      echo "诊断建议(504): 网关超时。上游响应超时，建议重试。" >&2
      ;;
    524)
      echo "诊断建议(524): 连接超时，可能通道拥挤。建议稍后重试。" >&2
      ;;
    000)
      echo "诊断建议(000): 网络或 TLS 层连接失败。请检查网络、代理与域名可达性。" >&2
      ;;
    *)
      echo "诊断建议($1): 请结合响应体中的 error.message 与平台日志进一步排查。" >&2
      ;;
  esac
}

decode_base64() {
  if base64 --help 2>&1 | grep -q -- '-d'; then
    base64 -d
  else
    base64 -D
  fi
}

normalize_ext() {
  case "$1" in
    jpeg|jpg)
      echo "jpg"
      ;;
    webp)
      echo "webp"
      ;;
    *)
      echo "png"
      ;;
  esac
}

DEFAULT_EXT="$(normalize_ext "${OUTPUT_FORMAT:-png}")"

save_candidate_image() {
  local KIND="$1"
  local VALUE="$2"
  local TIMESTAMP="$3"
  local INDEX="$4"
  local FILE=""

  if [[ "$KIND" == "b64" ]]; then
    FILE="$OUT_DIR/gpt-image-2-$TIMESTAMP-$INDEX.$DEFAULT_EXT"
    printf '%s' "$VALUE" | decode_base64 > "$FILE"
    echo "$FILE"
    return
  fi

  if [[ "$VALUE" =~ ^data:image/([^\;]+)\;base64,(.+)$ ]]; then
    local MEDIA_EXT DATA_B64
    MEDIA_EXT="$(normalize_ext "${BASH_REMATCH[1]}")"
    DATA_B64="${BASH_REMATCH[2]}"
    FILE="$OUT_DIR/gpt-image-2-$TIMESTAMP-$INDEX.$MEDIA_EXT"
    printf '%s' "$DATA_B64" | decode_base64 > "$FILE"
    echo "$FILE"
  else
    FILE="$OUT_DIR/gpt-image-2-$TIMESTAMP-$INDEX.$DEFAULT_EXT"
    curl -sSL "$VALUE" -o "$FILE"
    echo "$FILE"
  fi
}

extract_images_from_json() {
  local JSON_PAYLOAD="$1"
  local PREFIX="$2"
  local TIMESTAMP="$3"
  local FOUND=0

  while IFS= read -r CANDIDATE; do
    [[ -z "$CANDIDATE" ]] && continue
    FOUND=1
    local KIND VALUE
    KIND="${CANDIDATE%%:*}"
    VALUE="${CANDIDATE#*:}"
    STREAM_IMAGE_INDEX=$((STREAM_IMAGE_INDEX + 1))
    FILE=$(save_candidate_image "$KIND" "$VALUE" "$TIMESTAMP" "$STREAM_IMAGE_INDEX")
    echo "$PREFIX $FILE"
  done < <(jq -r '[ (.. | objects | .b64_json? // empty | "b64:" + .), (.. | objects | .url? // empty | "url:" + .) ][]' <<<"$JSON_PAYLOAD")

  return $((FOUND == 0))
}

parse_sse_file() {
  local SSE_FILE="$1"
  local TIMESTAMP="$2"
  local EVENT_NAME=""
  local EVENT_DATA=""

  # Parse SSE frames and extract image payloads from event JSON data.
  while IFS= read -r LINE || [[ -n "$LINE" ]]; do
    if [[ -z "$LINE" ]]; then
      if [[ -n "$EVENT_DATA" ]]; then
        if [[ "$EVENT_DATA" == "[DONE]" ]]; then
          echo "[SSE] 收到结束事件 [DONE]"
        elif jq -e . >/dev/null 2>&1 <<<"$EVENT_DATA"; then
          extract_images_from_json "$EVENT_DATA" "[SSE:${EVENT_NAME:-message}]" "$TIMESTAMP" || true
          if jq -e '.error' >/dev/null 2>&1 <<<"$EVENT_DATA"; then
            jq -r '"[SSE错误] " + (.error.message // (.error|tostring))' <<<"$EVENT_DATA" >&2
          fi
        fi
      fi
      EVENT_NAME=""
      EVENT_DATA=""
      continue
    fi

    if [[ "$LINE" == event:* ]]; then
      EVENT_NAME="${LINE#event: }"
      continue
    fi

    if [[ "$LINE" == data:* ]]; then
      local PART
      PART="${LINE#data: }"
      if [[ -z "$EVENT_DATA" ]]; then
        EVENT_DATA="$PART"
      else
        EVENT_DATA+=$'\n'"$PART"
      fi
    fi
  done < "$SSE_FILE"
}

STREAM_IMAGE_INDEX=0

if [[ "$STREAM" == "true" ]]; then
  STREAM_FILE="$OUT_DIR/gpt-image-2-stream-$(date +%Y%m%d-%H%M%S).sse"
  set +e
  HTTP_CODE=$(curl -sS -N -o "$STREAM_FILE" -w "%{http_code}" -X POST "$URL" \
    -H "Authorization: $AUTH_HEADER_VALUE" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD")
  CURL_RC=$?
  set -e

  if [[ "$CURL_RC" -ne 0 ]]; then
    echo "Request failed before receiving HTTP response (curl exit $CURL_RC)." >&2
    print_http_hint_zh "000"
    [[ -f "$STREAM_FILE" ]] && echo "$STREAM_FILE"
    exit 1
  fi

  if [[ "$HTTP_CODE" -lt 200 || "$HTTP_CODE" -ge 300 ]]; then
    if jq -e '.error' >/dev/null 2>&1 < "$STREAM_FILE"; then
      jq -r '.error.message // .error // .' < "$STREAM_FILE" >&2
    else
      echo "Request failed with HTTP $HTTP_CODE" >&2
      cat "$STREAM_FILE" >&2
    fi
    print_http_hint_zh "$HTTP_CODE"
    echo "$STREAM_FILE"
    exit 1
  fi

  echo "[SSE] 原始流文件: $STREAM_FILE"
  parse_sse_file "$STREAM_FILE" "$(date +%Y%m%d-%H%M%S)"
  echo "$STREAM_FILE"
  exit 0
fi

TMP_BODY="$OUT_DIR/.gpt-image-2-body-$$.json"
set +e
HTTP_CODE=$(curl -sS -o "$TMP_BODY" -w "%{http_code}" -X POST "$URL" \
  -H "Authorization: $AUTH_HEADER_VALUE" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")
CURL_RC=$?
set -e

if [[ "$CURL_RC" -ne 0 ]]; then
  rm -f "$TMP_BODY"
  echo "Request failed before receiving HTTP response (curl exit $CURL_RC)." >&2
  print_http_hint_zh "000"
  exit 1
fi

RESPONSE=$(cat "$TMP_BODY")
rm -f "$TMP_BODY"

if [[ "$HTTP_CODE" -lt 200 || "$HTTP_CODE" -ge 300 ]]; then
  if jq -e '.error' >/dev/null 2>&1 <<<"$RESPONSE"; then
    jq -r '.error.message // .error // .' <<<"$RESPONSE" >&2
  else
    echo "Request failed with HTTP $HTTP_CODE" >&2
    echo "$RESPONSE" >&2
  fi
  print_http_hint_zh "$HTTP_CODE"
  exit 1
fi

if jq -e '.error' >/dev/null 2>&1 <<<"$RESPONSE"; then
  jq -r '.error.message // .error // .' <<<"$RESPONSE" >&2
  exit 1
fi

COUNT=$(jq '.data | length // 0' <<<"$RESPONSE")
if [[ "$COUNT" == "0" ]]; then
  echo "Error: response did not include data[]. Raw response saved." >&2
  RAW_FILE="$OUT_DIR/gpt-image-2-response-$(date +%Y%m%d-%H%M%S).json"
  printf '%s\n' "$RESPONSE" > "$RAW_FILE"
  echo "$RAW_FILE"
  exit 1
fi

INDEX=0
jq -c '.data[]' <<<"$RESPONSE" | while IFS= read -r ITEM; do
  INDEX=$((INDEX + 1))
  TIMESTAMP=$(date +%Y%m%d-%H%M%S)

  B64=$(jq -r '.b64_json // empty' <<<"$ITEM")
  if [[ -n "$B64" ]]; then
    FILE=$(save_candidate_image "b64" "$B64" "$TIMESTAMP" "$INDEX")
    echo "$FILE"
    continue
  fi

  IMAGE_URL=$(jq -r '.url // empty' <<<"$ITEM")
  if [[ -n "$IMAGE_URL" ]]; then
    FILE=$(save_candidate_image "url" "$IMAGE_URL" "$TIMESTAMP" "$INDEX")
    echo "$FILE"
    continue
  fi

  RAW_FILE="$OUT_DIR/gpt-image-2-item-$TIMESTAMP-$INDEX.json"
  printf '%s\n' "$ITEM" > "$RAW_FILE"
  echo "$RAW_FILE"
done
