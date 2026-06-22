import json, sys

with open(r'C:\Users\HP\Desktop\flutter\DZALG\temp_rust_lesson14.json', 'r', encoding='utf-8') as f:
    d = json.load(f)

sys.stdout.reconfigure(encoding='utf-8')

print('Valid JSON OK')
print(f'id: {d["id"]}')
print(f'title: {d["title"]}')
print(f'order: {d["order_number"]}')
print(f'duration: {d["duration_minutes"]}min')
print(f'xp: {d["xp_reward"]}')
print(f'coins: {d["coins_reward"]}')
print(f'difficulty: {d["difficulty"]}')
print(f'prerequisites: {d["prerequisites"]}')
print(f'sections count: {len(d["sections"])}')
for s in d['sections']:
    print(f'  [{s["order_number"]}] "{s["title"]}" ({s["duration_minutes"]}min)')
    print(f'    quick_question: {"yes" if "quick_question" in s else "no"}')
    print(f'    live_code: {"yes" if "live_code" in s else "no"}')
    print(f'    visual: {"yes" if "visual" in s else "no"}')
    print(f'    analogy: {"yes" if "analogy" in s else "no"}')
print(f'micro_challenges count: {len(d["micro_challenges"])}')
for mc in d['micro_challenges']:
    print(f'  #{mc["order_number"]} {mc["title"]} [{mc["difficulty"]}] xp={mc["xp_reward"]}')
print(f'quiz questions: {len(d["quiz"]["questions"])}')
for q in d['quiz']['questions']:
    print(f'  Q{q["order_number"]}: {q["question_ar"][:60]}...')
print(f'quiz adaptive: {d["quiz"]["adaptive"]["enabled"]}')
print(f'resources: {len(d["resources"])}')
print(f'mind_map: {"yes" if "mind_map" in d else "no"}')
print(f'summary_mind_map: {"yes" if "summary_mind_map" in d else "no"}')
print(f'emotional_checkin: {"yes" if "emotional_checkin" in d else "no"}')
print(f'random_reward: {"yes" if "random_reward" in d else "no"}')
print(f'story_context: {"yes" if "story_context" in d else "no"}')
print('--- ALL VALID ---')
