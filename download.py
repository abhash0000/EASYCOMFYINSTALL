import os
import time
import requests
from threading import Thread

# Configuration
FILES = [
    {
        "name": "z_image_turbo_bf16.safetensors",
        "url": "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors",
        "path": "ComfyUI/models/checkpoints/z_image_turbo_bf16.safetensors"
    },
    {
        "name": "qwen_3_4b.safetensors",
        "url": "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/text_encoders/qwen_3_4b.safetensors",
        "path": "ComfyUI/models/clip/qwen_3_4b.safetensors"
    },
    {
        "name": "z_image_ae.safetensors",
        "url": "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors",
        "path": "ComfyUI/models/vae/z_image_ae.safetensors"
    }
]

class DownloadStats:
    def __init__(self, name):
        self.name = name
        self.downloaded = 0
        self.total = 0
        self.start_time = time.time()
        self.done = False

stats = {f['name']: DownloadStats(f['name']) for f in FILES}

def download_file(file_info):
    name = file_info['name']
    url = file_info['url']
    path = file_info['path']
    
    # Ensure directory exists
    os.makedirs(os.path.dirname(path), exist_ok=True)
    
    # Check for existing file to resume
    mode = 'ab'
    existing_size = os.path.getsize(path) if os.path.exists(path) else 0
    headers = {"Range": f"bytes={existing_size}-"} if existing_size > 0 else {}
    
    response = requests.get(url, headers=headers, stream=True, timeout=10)
    
    if existing_size > 0 and response.status_code == 206:
        stats[name].total = int(response.headers.get('content-range').split('/')[-1])
        stats[name].downloaded = existing_size
    else:
        stats[name].total = int(response.headers.get('content-length', 0))
        stats[name].downloaded = 0
        mode = 'wb'

    with open(path, mode) as f:
        for chunk in response.iter_content(chunk_size=1024 * 64):
            if chunk:
                f.write(chunk)
                stats[name].downloaded += len(chunk)
    
    stats[name].done = True

def print_dashboard():
    while any(not s.done for s in stats.values()):
        os.system('cls' if os.name == 'nt' else 'clear')
        print("="*70)
        print(" AB HASH - PYTHON MULTI-STREAM DOWNLOADER (WGET-STYLE)")
        print("="*70)
        
        for name, s in stats.items():
            if s.total > 0:
                pct = (s.downloaded / s.total) * 100
                speed = (s.downloaded - (os.path.getsize(next(f['path'] for f in FILES if f['name'] == name)) if os.path.exists(next(f['path'] for f in FILES if f['name'] == name)) else 0)) / (time.time() - s.start_time + 0.1)
                
                bar_len = 30
                filled = int(bar_len * pct / 100)
                arrow = ">" if filled > 0 and pct < 100 else ""
                bar = "=" * (filled - 1) + arrow + " " * (bar_len - filled)
                
                speed_str = f"{speed/1024/1024:.2f} MB/s" if pct < 100 else "COMPLETE"
                print(f"{name[:25]:<25} {pct:3.0f}% [{bar}] {speed_str}")
            else:
                print(f"{name[:25]:<25} Connecting...")
        
        time.sleep(0.5)

if __name__ == "__main__":
    threads = []
    for f in FILES:
        t = Thread(target=download_file, args=(f,))
        t.start()
        threads.append(t)
    
    print_dashboard()
    
    print("\n" + "="*70)
    print(" ALL DOWNLOADS COMPLETED.")
    print("="*70)