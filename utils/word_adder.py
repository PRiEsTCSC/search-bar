#!/usr/bin/env python3
"""
word_adder.py — Merge unique word content from one or more TXT/CSV files
into assets/assets.txt without introducing duplicates.

Usage:
    python3 utils/word_adder.py file1.txt file2.csv [file3.txt ...]

Behaviour:
  - TXT files: each line is treated as a single word (trimmed, lowercased).
  - CSV files: the first column of each non-empty row is extracted as a word.
  - Only alphabetic words shorter than 25 characters are kept.
  - Existing entries in assets/assets.txt are preserved.
  - New unique words are merged in and the entire list is resorted.
"""

import argparse
import csv
import os
import re
import sys

# Path to the master word list (relative to the project root).
ASSETS_FILE = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    'assets',
    'assets.txt',
)


def extract_words_from_txt(filepath: str) -> set[str]:
    """Return a set of cleaned, lowercased words from a plain-text file."""
    words: set[str] = set()
    with open(filepath, mode='r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            word = line.strip().lower()
            # Basic cleaning: skip empty lines, long lines, and non-alpha tokens.
            if word and len(word) < 25 and word.isalpha():
                words.add(word)
    return words


def extract_words_from_csv(filepath: str) -> set[str]:
    """Return a set of cleaned, lowercased words from the first column of a CSV."""
    words: set[str] = set()
    with open(filepath, mode='r', encoding='utf-8', errors='ignore') as f:
        reader = csv.reader(f)
        for row in reader:
            if row:
                word = row[0].strip().lower()
                if word and len(word) < 25 and word.isalpha():
                    words.add(word)
    return words


def load_existing_words(filepath: str) -> set[str]:
    """Load the existing words from *assets.txt* into a set."""
    if not os.path.exists(filepath):
        return set()
    words: set[str] = set()
    with open(filepath, mode='r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            word = line.strip().lower()
            if word:
                words.add(word)
    return words


def write_words(filepath: str, words: set[str]) -> None:
    """Write a sorted, unique set of words to *filepath*, one per line."""
    with open(filepath, mode='w', encoding='utf-8') as f:
        for word in sorted(words):
            f.write(f'{word}\n')


def main() -> None:
    parser = argparse.ArgumentParser(
        description='Merge unique words from TXT/CSV files into assets/assets.txt',
    )
    parser.add_argument(
        'files',
        metavar='FILE',
        nargs='+',
        help='One or more .txt or .csv files to extract words from',
    )
    args = parser.parse_args()

    new_words: set[str] = set()

    for filepath in args.files:
        if not os.path.exists(filepath):
            print(f'Warning: {filepath} not found — skipping.', file=sys.stderr)
            continue

        ext = os.path.splitext(filepath)[1].lower()
        if ext == '.csv':
            extracted = extract_words_from_csv(filepath)
        elif ext == '.txt':
            extracted = extract_words_from_txt(filepath)
        else:
            print(
                f'Warning: {filepath} has unsupported extension "{ext}" — '
                f'skipping.',
                file=sys.stderr,
            )
            continue

        print(f'Extracted {len(extracted)} words from {filepath}')
        new_words.update(extracted)

    if not new_words:
        print('No new words found. Nothing to do.')
        sys.exit(0)

    # Load the existing master list.
    existing = load_existing_words(ASSETS_FILE)
    before = len(existing)

    # Merge in the new words.
    existing.update(new_words)
    added = len(existing) - before

    # Write the merged, sorted result back.
    write_words(ASSETS_FILE, existing)

    print(f'\nDone — {ASSETS_FILE}')
    print(f'  Existing words: {before}')
    print(f'  Words added:    {added}')
    print(f'  Total:          {len(existing)}')


if __name__ == '__main__':
    main()