import gzip
import os

def optimize_dictionary(input_path, output_path):
    print(f"Reading {input_path}...")
    if not os.path.exists(input_path):
        print(f"Error: {input_path} not found!")
        return

    # 1. Read and clean words
    with open(input_path, 'r', encoding='utf-8') as f:
        # Lowercase, trim, and filter empty lines
        words = [line.strip().lower() for line in f if line.strip()]

    # 2. De-duplicate (keep only unique words)
    unique_words = list(set(words))

    # 3. Sort alphabetically
    unique_words.sort()

    # 4. Join words with a single newline character
    optimized_text = "\n".join(unique_words)

    # 5. Compress using maximum Gzip compression level (9)
    print(f"Compressing to {output_path}...")
    with gzip.open(output_path, 'wt', encoding='utf-8', compresslevel=9) as f_out:
        f_out.write(optimized_text)

    # Calculate stats
    original_size = os.path.getsize(input_path) / 1024
    compressed_size = os.path.getsize(output_path) / 1024
    reduction = (1 - (compressed_size / original_size)) * 100

    print("Optimization Complete!")
    print(f"Original size: {original_size:.2f} KB")
    print(f"Compressed size: {compressed_size:.2f} KB")
    print(f"File size reduction: {reduction:.2f}%")

if __name__ == "__main__":
    # Update these paths as needed
    optimize_dictionary("assets/assets.txt", "assets/assets.txt.gz")