#!/usr/bin/env python3
"""Merge new lessons into typescript_course.json. Usage: python merge_lessons.py START_INDEX TEMP_FILES..."""

import json
import os
import sys

source = r'C:\Users\HP\Desktop\flutter\DZALG'
course_path = os.path.join(source, 'assets', 'data', 'curriculum', 'typescript_course.json')

# Read current course
with open(course_path, 'r', encoding='utf-8') as f:
    course = json.load(f)

# Read temp lesson files and replace
start_idx = int(sys.argv[1])
temp_files = sys.argv[2:]

for i, temp_file in enumerate(temp_files):
    temp_path = os.path.join(source, temp_file)
    with open(temp_path, 'r', encoding='utf-8-sig') as f:
        new_lesson = json.load(f)
    lesson_idx = start_idx + i
    if lesson_idx < len(course['lessons']):
        course['lessons'][lesson_idx] = new_lesson
        print(f'Replaced lesson at index {lesson_idx} (id: {new_lesson["id"]})')
    else:
        course['lessons'].append(new_lesson)
        print(f'Appended lesson (id: {new_lesson["id"]})')

# Write back
with open(course_path, 'w', encoding='utf-8') as f:
    json.dump(course, f, ensure_ascii=False, indent=2)

print(f'Total lessons: {len(course["lessons"])}')
print('DONE')
