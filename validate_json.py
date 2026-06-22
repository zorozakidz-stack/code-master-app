import json
with open("temp_lesson51.json", "r", encoding="utf-8") as f:
    d = json.load(f)
print("Valid JSON OK")
print("Keys:", list(d.keys()))
print("Sections:", len(d["sections"]))
print("Micro-challenges:", len(d["micro_challenges"]))
print("Quiz questions:", len(d["quiz"]["questions"]))
print("order_number:", d["order_number"])
print("duration_minutes:", d["duration_minutes"])
print("xp_reward:", d["xp_reward"])
print("Reward type:", d["random_reward"]["type"])
