import os, re

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()
    
    # We want to replace .cgColor, with .cgColor as Any,
    # and .cgColor] with .cgColor as Any]
    # But ONLY in lines that look like they are setting gradient colors.
    
    new_content = re.sub(r'(\.cgColor)(\s*[,\]])', r'\1 as Any\2', content)
    
    if new_content != content:
        with open(filepath, 'w') as f:
            f.write(new_content)
        print(f"Fixed {filepath}")

dir_path = "/Users/blazingbeardman/Documents/Hemang Git/VitalityHub/VitalityHub/VitalityHub"
for root, dirs, files in os.walk(dir_path):
    for file in files:
        if file.endswith(".swift"):
            process_file(os.path.join(root, file))
