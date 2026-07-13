import re

# List all your input file paths here
input_files = ['assets/english_1.txt', 'assets/english_2.txt', 'assets/American Oxford 3000 Sorted.txt', 'assets/American Oxford 5000 excluding Oxford 3000 Sorted.txt']
output_file = 'assets/unique_words.txt'

# A set automatically ignores duplicates and has O(1) lookups
unique_words = set()

# Process files one by one to keep memory usage low
for file_path in input_files:
    try:
        with open(file_path, mode='r', encoding='utf-8') as f:
            for line in f:
                # Extract words, ignore case, and strip punctuation
                words = re.findall(r'\b\w+\b', line.lower())
                # Keep only words that contain letters (no pure numbers or mixed digit tokens)
                words = [w for w in words if not any(c.isdigit() for c in w)]
                unique_words.update(words)
    except FileNotFoundError:
        print(f"Warning: {file_path} not found. Skipping.")

# Write the unique words sorted alphabetically to the final text file
with open(output_file, mode='w', encoding='utf-8') as out_f:
    for word in sorted(unique_words):
        out_f.write(word + '\n')

print(f"Done! Extracted {len(unique_words)} unique words.")
