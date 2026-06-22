#!/usr/bin/env python3
"""Merge new lessons into a course JSON file."""
import json
import os
import sys

source = r'C:\Users\HP\Desktop\flutter\DZALG'

if len(sys.argv) < 3:
    print("Usage: merge_course.py COURSE_NAME START_INDEX TEMP_FILES...")
    print("Example: merge_course.py rust 0 temp_rust_lesson1.json")
    sys.exit(1)

course_name = sys.argv[1]
start_idx = int(sys.argv[2])
temp_files = sys.argv[3:]

course_path = os.path.join(source, 'assets', 'data', 'curriculum', f'{course_name}_course.json')

with open(course_path, 'r', encoding='utf-8') as f:
    course = json.load(f)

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

with open(course_path, 'w', encoding='utf-8') as f:
    json.dump(course, f, ensure_ascii=False, indent=2)

print(f'Total lessons: {len(course["lessons"])}')
print('DONE')
