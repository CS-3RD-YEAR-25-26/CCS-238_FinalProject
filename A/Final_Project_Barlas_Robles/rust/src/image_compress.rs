// Compiler: rustc 1.85.0 (Cargo)
// Crate: image v0.25.x

// nested import syntax brings multiple items from the image crate into scope at once
use image::{ImageReader, RgbImage};

// main returns a Result enum; Box<dyn Error> acts as a trait object so it can return
// different error types (both I/O errors and image decoding errors)
fn main() -> Result <(), Box<dyn std::error::Error>> {
    // ? is the error propagation operator: if open() or decode() returns an Err,
    // the function exits early and passes that error up instead of panicking
    let dynamic_img = ImageReader::open("src/random_dice.jpg")?.decode()?;

    // explicit type annotation (: RgbImage) on an immutable variable binding
    let rgb_img: RgbImage = dynamic_img.to_rgb8();

    // tuple destructuring unpacks the (u32, u32) return value into two separate variables
    let (width, height) = rgb_img.dimensions();
    let (new_width, new_height) = (width/2, height/2);

    // variables are immutable by default in Rust, so `mut` is required to write pixels into it later
    let mut output_img = RgbImage::new(new_width, new_height);

    // 0..new_height is an exclusive Range iterator (runs from 0 up to new_height - 1)
    for out_y in 0..new_height {
        for out_x in 0..new_width {
            let (sx, sy) = (out_x * 2, out_y * 2);

            // fixed-size stack array [[u8; 3]; 4].
            // .0 accesses the first inner field of the Rgb tuple struct (the [R, G, B] byte array)
            let block = [
                rgb_img.get_pixel(sx, sy).0,
                rgb_img.get_pixel(sx + 1, sy).0,
                rgb_img.get_pixel(sx, sy + 1).0,
                rgb_img.get_pixel(sx + 1, sy + 1).0,
            ];

            // initializes a mutable 3-element array of u8 zeros
            let mut avg = [0u8; 3];
            for c in 0..3 {
                // iterator chain using a closure (|p| ...) to transform each pixel.
                // `as u16` explicitly casts u8 to a wider integer type so summing 4 pixels doesn't overflow
                let sum: u16 = block.iter().map(|p| p[c] as u16).sum();
                avg[c] = (sum / 4) as u8;
            }

            // wraps the raw [u8; 3] array in the image::Rgb tuple struct and writes it to the buffer
            output_img.put_pixel(out_x, out_y, image::Rgb(avg));
        }
    }

    // propagates any file-writing error via ?
    output_img.save("compressed_dice.jpg")?;

    // returns the unit type () wrapped in Ok to satisfy the Result return signature
    Ok(())
}
