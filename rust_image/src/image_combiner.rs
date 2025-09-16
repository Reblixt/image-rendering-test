use anyhow::{Context, Result};
use image::{ImageBuffer, Rgba, RgbaImage, DynamicImage, GenericImageView};
use std::path::Path;

pub struct CombineImagesOptions {
    pub back_image_path: String,
    pub skin_image_path: String,
    pub output_path: String,
    pub width: Option<u32>,
    pub height: Option<u32>,
}

pub fn combine_images(options: CombineImagesOptions) -> Result<()> {
    // Load the background image
    let back_image = image::open(&options.back_image_path)
        .with_context(|| format!("Failed to load background image: {}", options.back_image_path))?;
    
    // Load the skin image
    let skin_image = image::open(&options.skin_image_path)
        .with_context(|| format!("Failed to load skin image: {}", options.skin_image_path))?;
    
    // Determine target size
    let target_size = if let (Some(w), Some(h)) = (options.width, options.height) {
        (w, h)
    } else {
        let (back_w, back_h) = back_image.dimensions();
        (back_w, back_h)
    };
    
    // Ensure 1:1 aspect ratio
    let size = std::cmp::max(target_size.0, target_size.1);
    
    // Resize images to the target size with transparency preservation
    let back_resized = resize_with_transparency(&back_image, size, size);
    let skin_resized = resize_with_transparency(&skin_image, size, size);
    
    // Combine the images
    let combined = overlay_images(&back_resized, &skin_resized)?;
    
    // Save the result
    combined.save(&options.output_path)
        .with_context(|| format!("Failed to save combined image: {}", options.output_path))?;
    
    println!("Combined image saved to: {} ({}x{})", options.output_path, size, size);
    
    Ok(())
}

fn resize_with_transparency(img: &DynamicImage, width: u32, height: u32) -> RgbaImage {
    // Convert to RGBA to preserve transparency
    let rgba_img = img.to_rgba8();
    
    // Create a new transparent canvas
    let mut canvas = ImageBuffer::from_pixel(width, height, Rgba([0, 0, 0, 0]));
    
    // Resize the image while maintaining aspect ratio
    let resized = image::imageops::resize(&rgba_img, width, height, image::imageops::FilterType::Lanczos3);
    
    // Calculate center position for the resized image
    let (img_width, img_height) = resized.dimensions();
    let x_offset = (width.saturating_sub(img_width)) / 2;
    let y_offset = (height.saturating_sub(img_height)) / 2;
    
    // Copy the resized image onto the canvas
    image::imageops::overlay(&mut canvas, &resized, x_offset.into(), y_offset.into());
    
    canvas
}

fn overlay_images(background: &RgbaImage, foreground: &RgbaImage) -> Result<RgbaImage> {
    let (width, height) = background.dimensions();
    let mut result = background.clone();
    
    // Blend the foreground onto the background
    for (x, y, foreground_pixel) in foreground.enumerate_pixels() {
        if x < width && y < height {
            let background_pixel = result.get_pixel(x, y);
            let blended = alpha_blend(*background_pixel, *foreground_pixel);
            result.put_pixel(x, y, blended);
        }
    }
    
    Ok(result)
}

fn alpha_blend(background: Rgba<u8>, foreground: Rgba<u8>) -> Rgba<u8> {
    let bg = background.0;
    let fg = foreground.0;
    
    let alpha_fg = fg[3] as f32 / 255.0;
    let alpha_bg = bg[3] as f32 / 255.0;
    
    // If foreground is fully transparent, return background
    if alpha_fg == 0.0 {
        return background;
    }
    
    // If foreground is fully opaque, return foreground
    if alpha_fg == 1.0 {
        return foreground;
    }
    
    // Alpha blending formula
    let alpha_out = alpha_fg + alpha_bg * (1.0 - alpha_fg);
    
    if alpha_out == 0.0 {
        return Rgba([0, 0, 0, 0]);
    }
    
    let r = ((fg[0] as f32 * alpha_fg + bg[0] as f32 * alpha_bg * (1.0 - alpha_fg)) / alpha_out) as u8;
    let g = ((fg[1] as f32 * alpha_fg + bg[1] as f32 * alpha_bg * (1.0 - alpha_fg)) / alpha_out) as u8;
    let b = ((fg[2] as f32 * alpha_fg + bg[2] as f32 * alpha_bg * (1.0 - alpha_fg)) / alpha_out) as u8;
    let a = (alpha_out * 255.0) as u8;
    
    Rgba([r, g, b, a])
}

pub fn combine_images_from_assets(
    back_image_name: &str,
    skin_image_name: &str,
    output_name: &str,
    size: Option<u32>,
) -> Result<()> {
    let assets_dir = Path::new("..").join("assets");
    let back_image_path = assets_dir.join("Back").join(back_image_name);
    let skin_image_path = assets_dir.join("Skin").join(skin_image_name);
    let output_path = Path::new("output").join(output_name);
    
    // Create output directory if it doesn't exist
    std::fs::create_dir_all("output")
        .context("Failed to create output directory")?;
    
    combine_images(CombineImagesOptions {
        back_image_path: back_image_path.to_string_lossy().to_string(),
        skin_image_path: skin_image_path.to_string_lossy().to_string(),
        output_path: output_path.to_string_lossy().to_string(),
        width: size,
        height: size,
    })
}