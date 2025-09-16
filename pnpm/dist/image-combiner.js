"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.combineImages = combineImages;
exports.combineImagesFromAssets = combineImagesFromAssets;
const sharp_1 = __importDefault(require("sharp"));
const path_1 = require("path");
const fs_1 = require("fs");
async function combineImages(options) {
    const { backImagePath, skinImagePath, outputPath, width, height } = options;
    try {
        // Get metadata from background image to determine dimensions
        const backMetadata = await (0, sharp_1.default)(backImagePath).metadata();
        const targetSize = width && height ? { width, height } :
            backMetadata.width && backMetadata.height ?
                { width: backMetadata.width, height: backMetadata.height } :
                { width: 1024, height: 1024 }; // Default 1:1 fallback
        // Ensure 1:1 aspect ratio
        const size = Math.max(targetSize.width, targetSize.height);
        const backImage = (0, sharp_1.default)(backImagePath)
            .resize(size, size, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } });
        const skinImage = await (0, sharp_1.default)(skinImagePath)
            .resize(size, size, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
            .png()
            .toBuffer();
        await backImage
            .composite([{ input: skinImage, blend: 'over' }])
            .png()
            .toFile(outputPath);
        console.log(`Combined image saved to: ${outputPath} (${size}x${size})`);
    }
    catch (error) {
        console.error('Error combining images:', error);
        throw error;
    }
}
async function combineImagesFromAssets(backImageName, skinImageName, outputName = 'combined.png', size) {
    const assetsDir = (0, path_1.join)(process.cwd(), '..', 'assets');
    const backImagePath = (0, path_1.join)(assetsDir, 'Back', backImageName);
    const skinImagePath = (0, path_1.join)(assetsDir, 'Skin', skinImageName);
    const outputPath = (0, path_1.join)(process.cwd(), 'output', outputName);
    try {
        await fs_1.promises.mkdir((0, path_1.join)(process.cwd(), 'output'), { recursive: true });
    }
    catch {
        // Directory already exists
    }
    return combineImages({
        backImagePath,
        skinImagePath,
        outputPath,
        width: size,
        height: size
    });
}
//# sourceMappingURL=image-combiner.js.map