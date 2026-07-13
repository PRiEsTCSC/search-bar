import csv

# Define your file paths
input_file = 'assets/Pidgin English wordlist_350.csv'
output_file = 'assets/pidgin_english_words.txt'

with open(input_file, mode='r', encoding='utf-8') as csv_in:
    with open(output_file, mode='w', encoding='utf-8') as txt_out:
        
        # Read the CSV file row by row
        reader = csv.reader(csv_in)
        
        for row in reader:
            if row: # Skip empty rows
                # Extract just the word (first column), skip the sentiment score
                word = row[0].strip()
                if word:
                    txt_out.write(word + "\n")
print("Done")
