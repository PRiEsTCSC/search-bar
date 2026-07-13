import os

files = ['assets/unique_words.txt', 'assets/igbo.txt', 'assets/pidgin_english_words.txt']
output_file = 'assets/assets.txt'
unique_words = set()

for file_path in files:
    if os.path.exists(file_path):
        with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
            for line in f:
                # Clean whitespace and convert to lowercase
                word = line.strip().lower()
                
                # Basic cleaning: skip empty lines, long lines (definitions), or numbers
                if word and len(word) < 25 and word.isalpha():
                    unique_words.add(word)

# Sort words alphabetically so lookups are visually structured
with open(output_file, 'w', encoding='utf-8') as out:
    for word in sorted(unique_words):
        out.write(f'{word}\n')

print(f'Done! Created {output_file} with {len(unique_words)} unique, cleaned words.')
