---
name: gpt-image-2
description: "Use when: generating images with the 4sapi GPT image endpoint, gpt-image-2, 图片生成, 生成图片, AI 作图, 文生图, image generation. Provides a safe curl-based workflow that reads the API key from environment variables instead of storing secrets in prompts or files."
---

# GPT Image 2 via 4sapi

Use this skill when the user asks to generate an image with the 4sapi image generation endpoint or explicitly mentions `gpt-image-2`.

## Security Rules

- Never write API keys into generated files, shell history, logs, prompts, or final answers.
- Do not echo the API key back to the user.
- Read the key from `GPT_IMAGE_2_API_KEY` first, or `FOUR_SAPI_API_KEY` as a fallback.
- If no key is configured, ask the user to set it in their shell environment.

## Defaults

- Model: `gpt-image-2`
- Endpoint: `https://4sapi.com/v1/images/generations`
- Default size: omitted (let provider default to `auto`)
- Default output directory: current working directory
- Default auth header format: raw key in `Authorization` (not `Bearer`)

## Generate Image

Use the bundled helper script:

```bash
~/.agents/skills/gpt-image-2/scripts/generate-image.sh \
  --prompt "A cinematic portrait of a traveler before a grand fantasy stone city gate" \
  --out-dir ./generated-images \
  --size 1024x1024
```

The helper accepts:

- `--prompt <text>`: required image prompt.
- `--out-dir <dir>`: directory for downloaded image files.
- `--size <size>`: optional. One of `1024x1024`, `1536x1024`, `1024x1536`, `2048x2048`, `2048x1152`, `3840x2160`, `2160x3840`.
- `--n <number>`: number of images.
- `--model <id>`: override model, default `gpt-image-2`.
- `--quality <value>`: optional. `low | medium | high | auto`.
- `--background <value>`: optional. `auto | opaque`.
- `--response-format <value>`: optional. `b64_json | url`.
- `--stream <bool>`: optional. If `true`, request SSE stream and save output as `.sse`.
- `--instructions <text>`: optional system-style instruction passthrough.
- `--output-format <value>`: optional. `png | jpeg | webp`.
- `--output-compression <0..100>`: optional compression for `jpeg/webp`.
- `--partial-images <number>`: optional partial image events for streaming mode.
- `--moderation <value>`: optional. `auto | low`.
- `--auth-scheme <raw|bearer>`: optional auth header mode.
- `--url <endpoint>`: override endpoint.
- `--extra-json <json>`: merge additional JSON fields into the request body, useful for vendor-specific parameters.

Notes:

- Do not pass `--size auto`. Omit `--size` to use default automatic sizing.
- `background=transparent` is not supported by this provider path.
- In streaming mode, the helper now parses SSE events and extracts image payloads (`b64_json` or `url`) into files automatically.
- On common HTTP failures (`400/401/403/404/405/413/429/500/503/504/524`) and network-level failures, the helper prints Chinese diagnostics.

## Environment Setup

If the key is not available in the current terminal, ask the user to run one of these outside chat:

```bash
export GPT_IMAGE_2_API_KEY="YOUR_API_KEY"
```

or:

```bash
export FOUR_SAPI_API_KEY="YOUR_API_KEY"
```

For persistent setup on macOS zsh, the user may add the export line to `~/.zshrc` themselves.

## Prompting Guidance

For natural image results, include:

- Subject identity and clothing preservation requirements.
- Composition and pose.
- Background style and material details.
- Lighting, shadows, perspective, camera/lens, and realism instructions.
- Negative constraints such as no text, no watermark, no UI, no distorted hands.

## 4sapi Behavior Notes

- Living artist names may trigger `moderation_blocked` (for example: direct name references).
- In multi-image requests, moderation may reduce actual returned image count without returning `moderation_blocked` for the whole request.
- Prefer style descriptors instead of copyrighted names, logos, celebrity likenesses, or protected characters.
- Chinese prompts are supported; keep generated text-heavy images to a minimum for better quality.

## Reference Image Limitation

This endpoint is `/v1/images/generations`, so treat it as text-to-image unless the provider documents extra fields for reference images. Do not invent image-reference parameters. If the user needs image-to-image or character reference preservation, ask for the provider's supported parameter schema or use another configured tool that supports subject/reference images.

If user explicitly needs image editing/inpainting for `gpt-image-2`, check the provider's dedicated edit endpoint first.
