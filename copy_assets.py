import os
import shutil

src_dir = "assets/data"
dest_dir = "assets/data/curriculum"

files = ["courses.json", "projects.json", "game_questions.json", "game_content.json"]

os.makedirs(dest_dir, exist_ok=True)

for file in files:
    src_path = os.path.join(src_dir, file)
    dest_path = os.path.join(dest_dir, file)
    if os.path.exists(src_path):
        shutil.copy2(src_path, dest_path)
        print(f"Successfully copied {file} to {dest_dir}")
    else:
        print(f"Source file {file} not found!")
