'''
 Copyright (C) 2026  Nima Fanniasl

 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation; version 3.

 tunlbox is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
  along with this program.  If not, see <http://www.gnu.org/licenses/>.
'''

import requests

import system_manager
import config_manager

singbox_prosses = None

def initialize():
    result = config_manager.initialize()

    return result

def activate():
    global singbox_prosses

    selected_config_file = config_manager.get_config_file_path()

    command = f'./bin/sing-box/sing-box run -c {selected_config_file}'
    
    singbox_prosses = system_manager.run_with_sudo(command)

    return "started"

def deactivate():
    global singbox_prosses

    if singbox_prosses:
      singbox_prosses.terminate()
      singbox_prosses = None

    return "stopped"

def test_connection():
    try:
      req = requests.get("https://api.ip.sb/geoip").json()
      return f"Success: {req['ip']} - {req['country']}"
    except:
       return "Request Failed"