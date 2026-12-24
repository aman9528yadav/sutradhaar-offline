import os
import shutil
import sys

source_skills = os.path.abspath('.artifacts/gravitas/skills')
source_plugins = os.path.abspath('.artifacts/gravitas/plugins')
target_dir = os.path.abspath('C:/Users/Admin/.android-studio/skills')

print(f"Source skills: {source_skills}")
print(f"Source plugins: {source_plugins}")
print(f"Target dir: {target_dir}")

os.makedirs(target_dir, exist_ok=True)

if os.path.exists(source_skills):
    for item in os.listdir(source_skills):
        s = os.path.join(source_skills, item)
        d = os.path.join(target_dir, item)
        if os.path.isdir(s):
            if os.path.exists(d):
                shutil.rmtree(d)
            shutil.copytree(s, d)
            print(f"Installed skill: {item}")

if os.path.exists(source_plugins):
    for item in os.listdir(source_plugins):
        if item == 'README.md':
            continue
        s = os.path.join(source_plugins, item)
        d = os.path.join(target_dir, item)
        if os.path.isdir(s):
            if os.path.exists(d):
                shutil.rmtree(d)
            shutil.copytree(s, d)
            print(f"Installed plugin skill: {item}")

print("Done installing skills!")
