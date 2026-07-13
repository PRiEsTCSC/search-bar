with open("assets/igbo_english_words.txt", "r", encoding="utf-8") as fin:
    with open("assets/igbo.txt", "w", encoding="utf-8") as fout:
        for line in fin:
            fout.write(line.replace(",", "\n"))
