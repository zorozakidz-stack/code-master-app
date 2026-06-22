import os
import re

seeds_dir = r'c:\Users\HP\Desktop\flutter\DZALG\lib\src\data\datasources\local\seeds'
files = [
    'automation_seed.dart',
    'cybersecurity_seed.dart',
    'dart_seed.dart',
    'javascript_seed.dart',
    'python_seed.dart',
    'sql_seed.dart',
    'cpp_seed.dart',
    'java_seed.dart',
    'kali_linux_seed.dart',
    'kali_seed.dart'
]

def fix_file(filename):
    path = os.path.join(seeds_dir, filename)
    if not os.path.exists(path):
        print(f"File not found: {filename}")
        return
    
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()

    # 1. Convert triple-quoted 'content' and 'code_example' to raw strings
    content = re.sub(r"'(content|code_example)':\s*'''", r"'\1': r'''", content)
    
    # 2. Escape any $ followed by an uppercase letter or word that looks like a variable
    # but only if it's NOT already escaped and NOT in a raw string (this is hard with regex)
    # Actually, the most common issue is in quiz answers or titles where it's not a raw string.
    
    # For simplicity, let's escape common Bash/Environment variables and $ symbols
    # $NAME, $USER, $PATH, $1, $2, $@, $password, $weather
    vars_to_escape = ['NAME', 'USER', 'PATH', '1', '2', '0', '@', 'password', 'weather', 'temp', 'data']
    for var in vars_to_escape:
        # Match $VAR but not \$VAR
        content = re.sub(r'(?<!\\)\$' + var, r'\$' + var, content)

    # Specific fix for '$' character in answers
    content = re.sub(r"(?<!\\)\$'", r"\$'", content)

    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"Fixed {filename}")

for f in files:
    fix_file(f)
