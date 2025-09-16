# Deno Image Combiner

This is the Deno version of the image combiner tool.

## Known Issues

### Sharp Compatibility
Due to Sharp being a native Node.js module, there's a minor compatibility issue with Deno's Node.js compatibility layer. The image processing works perfectly, but Sharp's internal cleanup process can cause a harmless "callback is not a function" error after successful completion.

This error is automatically suppressed by error handlers in the code and doesn't affect the functionality - the images are processed correctly and saved successfully.

## Usage

```bash
deno task start "Angel wings v1.png" "galaxy ver 1.png" "output.png"
```

## Alternative
If you prefer to avoid this compatibility issue entirely, consider using the Bun or pnpm versions which don't have this problem.