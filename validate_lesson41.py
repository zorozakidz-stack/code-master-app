import json

with open(r'C:\Users\HP\Desktop\flutter\DZALG\temp_lesson41.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

print('== Valid JSON')

fields = ['id', 'title', 'description', 'order_number', 'duration_minutes', 'xp_reward',
          'story_context', 'sections', 'micro_challenges', 'emotional_checkin',
          'quiz', 'random_reward', 'resources', 'mind_map', 'summary_mind_map']
for f in fields:
    assert f in data, 'Missing: ' + f
print('OK All top-level fields present (' + str(len(fields)) + ')')

assert data['id'] == 'typescript-41'
assert data['order_number'] == 41
assert data['duration_minutes'] == 17
assert data['xp_reward'] == 28
print('OK order_number=41, duration_minutes=17, xp_reward=28')

sc = data['story_context']
for k in ['character', 'app_name', 'challenge', 'mood']:
    assert k in sc, 'Missing story_context.' + k
assert sc['character'] == 'أليكس'
print('OK story_context complete')

assert len(data['sections']) == 5
for i, sec in enumerate(data['sections']):
    for k in ['title', 'content', 'visual', 'analogy', 'quick_question', 'live_code']:
        assert k in sec, 'Section ' + str(i+1) + ' missing ' + k
    assert sec['visual']['type'] == 'image'
    assert sec['live_code']['run_button'] == True
    qq = sec['quick_question']
    assert len(qq['options']) == 4
    assert isinstance(qq['correct_index'], int)
print('OK All 5 sections valid')

assert len(data['micro_challenges']) == 8
ids = set()
counts = {'easy': 0, 'medium': 0, 'hard': 0}
for mc in data['micro_challenges']:
    assert mc['id'] not in ids, 'Duplicate id: ' + mc['id']
    ids.add(mc['id'])
    counts[mc['difficulty']] = counts.get(mc['difficulty'], 0) + 1
    if mc['options']:
        assert 0 <= mc['correct_index'] < len(mc['options'])
    else:
        assert mc['correct_index'] == -1
        assert '___' in mc['initial_code']
    d = mc['difficulty']
    if d == 'easy':
        assert mc['time_limit_seconds'] == 15
    elif d == 'medium':
        assert 20 <= mc['time_limit_seconds'] <= 25
    elif d == 'hard':
        assert mc['time_limit_seconds'] == 30
print('OK 8 micro_challenges: {} easy, {} medium, {} hard'.format(counts['easy'], counts['medium'], counts['hard']))

ec = data['emotional_checkin']
assert 'prompt' in ec
assert len(ec['options']) == 4
for opt in ec['options']:
    for k in ['emoji', 'label', 'description']:
        assert k in opt
print('OK emotional_checkin with 4 options')

qz = data['quiz']
assert qz['adaptive'] == True
assert len(qz['questions']) == 4
for q in qz['questions']:
    for k in ['id', 'question', 'options', 'correct', 'explanation']:
        assert k in q
    assert q['correct'] in q['options'], q['id'] + ': correct not in options'
print('OK quiz: adaptive=True, 4 questions')

rr = data['random_reward']
assert rr['type'] == 'coins'
assert isinstance(rr['amount'], int)
assert rr['amount'] > 0
print('OK random_reward: type=coins, amount=' + str(rr['amount']))

assert len(data['resources']) == 2
for r in data['resources']:
    assert 'title' in r and 'url' in r
print('OK 2 resources')

mm = data['mind_map']
assert 'central_node' in mm
assert len(mm['children']) == 5
for c in mm['children']:
    assert 'node' in c and 'children' in c
    assert isinstance(c['children'], list)
print('OK mind_map with 5 children nodes')

sm = data['summary_mind_map']
assert 'central_node' in sm
assert len(sm['sub_nodes']) >= 5
print('OK summary_mind_map with {} sub_nodes'.format(len(sm['sub_nodes'])))

print()
print('ALL VALIDATIONS PASSED')
