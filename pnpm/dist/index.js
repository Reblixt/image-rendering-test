"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const image_combiner_1 = require("./image-combiner");
async function main() {
    const args = process.argv.slice(2);
    if (args.length < 2) {
        console.log('Usage: pnpm start <back-image> <skin-image> [output-name]');
        console.log('Example: pnpm start background.jpg skin.png combined.png');
        process.exit(1);
    }
    const [backImage, skinImage, outputName] = args;
    try {
        await (0, image_combiner_1.combineImagesFromAssets)(backImage, skinImage, outputName);
        console.log('✅ Images combined successfully!');
    }
    catch (error) {
        console.error('❌ Failed to combine images:', error);
        process.exit(1);
    }
}
if (require.main === module) {
    main();
}
//# sourceMappingURL=index.js.map