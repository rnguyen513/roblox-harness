"""Sequential final viewport inspection and focused window/UI regression."""
import subprocess,sys
from pathlib import Path
commands=[
 [sys.executable,'games/prism-palace/dev/v4/gallery.py','--models-only'],
 [sys.executable,'games/prism-palace/dev/v4/ui_gallery.py'],
 ['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/visual.playtest.json','--output','artifacts/prism-v4/visual-final'],
]
for args in commands:subprocess.run(args,check=True)
