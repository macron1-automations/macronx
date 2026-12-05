# Vision processing

When an inbox item is created with an image attachment (png, jpeg, gif, webp, or heic/heif), the system automatically:

1. **Converts** HEIC/HEIF images to JPEG (`Image::ConvertHeicToJpegJob`).
2. **Downsamples** oversized images exceeding `1280px` on either dimension to `1280x1280>` at quality `85` (`Image::DownsampleJob`) so they fit within the vision model's context window.
3. **Analyzes** the first supported image attachment using the configured vision model (`VISION_API_BASE` / `VISION_MODEL`) and the workflow's optional `vision_prompt` (or a default description prompt) via `Image::DescribeJob`.
4. **Stores** the result in `metadata["vision_response"]`.

The vision analysis is then available for workflows via the `{{vision_response}}` tag in the prompt template.

## Workflow prompt example

```text
Analyze the following image description:

{{vision_response}}
```

When the workflow runs, `{{vision_response}}` is replaced with the vision model's output. Image attachments are automatically excluded from the main LLM request when `vision_response` is present to avoid redundant processing or errors with text-only models.

## Supported image formats

- `image/png`
- `image/jpeg`
- `image/gif`
- `image/webp`
- `image/heic`, `image/heif`, `image/x-heic`, `image/x-heif` (auto-converted to `image/jpeg`)
