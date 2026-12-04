import json

files = [
    "android/app/google-services.json",
    "android/google-services.json"
]

for path in files:
    try:
        value = open(path, encoding="utf-8").read()
        levels = 0

        while isinstance(value, str) and levels < 15:
            value = json.loads(value)
            levels += 1

        if not isinstance(value, dict):
            raise ValueError("Not a JSON object")

        if "project_info" not in value or "client" not in value:
            raise ValueError("Firebase fields missing")

        with open(path, "w", encoding="utf-8") as f:
            json.dump(value, f, indent=2)

        print(path, "REPAIRED", "Levels:", levels)

    except Exception as e:
        print(path, "NOT REPAIRED:", type(e).__name__, str(e))
