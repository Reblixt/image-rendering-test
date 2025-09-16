import sharp from 'sharp';
import { join } from '@std/path';

export interface CombineImagesOptions {
  backImagePath: string;
  skinImagePath: string;
  outputPath: string;
  width?: number;
  height?: number;
}

export async function combineImages(options: CombineImagesOptions): Promise<void> {
  const { backImagePath, skinImagePath, outputPath, width, height } = options;

  try {
    // Get metadata from background image to determine dimensions
    const backMetadata = await sharp(backImagePath).metadata();
    const targetSize = width && height ? { width, height } : 
                       backMetadata.width && backMetadata.height ? 
                       { width: backMetadata.width, height: backMetadata.height } : 
                       { width: 1024, height: 1024 }; // Default 1:1 fallback

    // Ensure 1:1 aspect ratio
    const size = Math.max(targetSize.width, targetSize.height);

    const backImage = sharp(backImagePath)
      .resize(size, size, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } });
    
    const skinImage = await sharp(skinImagePath)
      .resize(size, size, { fit: 'contain', background: { r: 0, g: 0, b: 0, alpha: 0 } })
      .png()
      .toBuffer();

    await backImage
      .composite([{ input: skinImage, blend: 'over' }])
      .png()
      .toFile(outputPath);

    // Force cleanup of Sharp resources
    if (typeof sharp.cache === 'function') {
      sharp.cache(false);
      sharp.cache({ files: 0, items: 0 });
    }

    console.log(`Combined image saved to: ${outputPath} (${size}x${size})`);
  } catch (error) {
    console.error('Error combining images:', error);
    throw error;
  }
}

export async function combineImagesFromAssets(
  backImageName: string,
  skinImageName: string,
  outputName: string = 'combined.png',
  size?: number
): Promise<void> {
  const assetsDir = join(Deno.cwd(), '..', 'assets');
  const backImagePath = join(assetsDir, 'Back', backImageName);
  const skinImagePath = join(assetsDir, 'Skin', skinImageName);
  const outputPath = join(Deno.cwd(), 'output', outputName);

  try {
    await Deno.mkdir(join(Deno.cwd(), 'output'), { recursive: true });
  } catch {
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