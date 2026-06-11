import os
import json

APP_ID = "com.smartnima.tunlbox"
APP_CONFIG_DIR = os.path.expanduser(f"~/.config/{APP_ID}")
APP_DATA_DIR = os.path.expanduser(f"~/.local/share/{APP_ID}")

CONFIGS_DIR = os.path.join(APP_DATA_DIR, "configs")
CONFIGS_FILE = os.path.join(APP_DATA_DIR, "configs.json")

_configs_file = None
_selected_index = 0

def initialize():
    global _configs_file
    global _selected_index
    
    os.makedirs(APP_CONFIG_DIR, exist_ok=True)
    os.makedirs(APP_DATA_DIR, exist_ok=True)

    os.makedirs(CONFIGS_DIR, exist_ok=True)

    if not os.path.isfile(CONFIGS_FILE):
        with open(CONFIGS_FILE, "w") as _configs_file:
            _configs_file.write(
                json.dumps({"selected": None, "configs": []}, indent=2)
            )
                
    _configs_file = load_configs_file()
    _selected_index = _configs_file["selected"] if _configs_file["selected"] != None else 0
    
    return {"success": True, "configs": _configs_file["configs"], "selected": _selected_index}

def load_configs_file():
    with open(CONFIGS_FILE, "r") as configs_file:
        return json.load(configs_file)

def save_configs_file(content):
    with open(CONFIGS_FILE, "w") as configs_file:
        configs_file.write(json.dumps(content, indent=2))
        return True

def add_simple_config(name, protocol, address, port):
    global _configs_file
    global _selected_index
    
    with open("templates/simpletunnel.json") as template_file:
        template = json.load(template_file)
    
    config_json = template
    config_json["outbounds"][0]["type"] = protocol.lower()
    config_json["outbounds"][0]["server"] = address
    config_json["outbounds"][0]["server_port"] = int(port)

    config_id = name.lower().replace(" ", "-")

    with open(os.path.join(CONFIGS_DIR, f"{config_id}.json"), "w") as config_file:
        config_file.write(json.dumps(config_json, indent=2))
    
    _configs_file["configs"].append(
        {
            "id": config_id,
            "name": name,
            "protocol": protocol,
            "address": address,
            "port": port,
            "ping": "-",
        }
    )
        
    _selected_index = len(_configs_file["configs"]) - 1
    _configs_file["selected"] = _selected_index
        
    save_configs_file(_configs_file)
    
    return {"success": True, "configs": _configs_file["configs"], "selected": _selected_index}

def delete_config(config_id):
    global _configs_file
    
    _configs_file["configs"] = [config for config in _configs_file["configs"] if config["id"] != config_id]
    
    _selected_index = _configs_file["selected"] - 1 if _configs_file["selected"] > 0 else 0
    _configs_file["selected"] = _selected_index
    
    save_configs_file(_configs_file)
    
    config_file_path = os.path.join(CONFIGS_DIR, f"{config_id}.json")
    
    if os.path.exists(config_file_path):
        os.remove(config_file_path)
        
    return {"success": True, "configs": _configs_file["configs"], "selected": _selected_index}

def set_selected(config_index):
    global _configs_file
    global _selected_index
        
    _selected_index = config_index
    _configs_file["selected"] = _selected_index
    
    save_configs_file(_configs_file)
    
    return True

def get_config_file_path():
    global _configs_file
    global _selected_index
    
    config_id = _configs_file["configs"][_selected_index]["id"]
    return os.path.join(CONFIGS_DIR, f"{config_id}.json")

def get_selected_index():
    global _selected_index
    
    return _selected_index