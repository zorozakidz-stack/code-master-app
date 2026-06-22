import json

lesson = {
    'id': 'rust-37',
    'order_number': 37,
    'title': 'Mutex و Arc: المشاركة الآمنة بين الخيوط',
    'duration_minutes': 18,
    'xp_reward': 28,
    'description': 'Mutex للاستبعاد المتبادل، poisoning، Arc للعد المرجعي الذري، نمط Arc<Mutex<T>> للمشاركة بين الخيوط، ومقارنة مع RwLock',
    'sections': [
        {
            'title': 'Mutex (الاستبعاد المتبادل)'
        },
        {
            'title': 'تسمم القفل (Poisoning)'
        },
        {
            'title': 'Arc (العد المرجعي الذري)'
        },
        {
            'title': 'نمط Arc<Mutex<T>>'
        },
        {
            'title': 'أداء وتوصيات'
        }
    ],
    'micro_challenges': [
        {
            'id': 'rust-37-mc-1',
            'order': 1,
            'type': 'code_completion',
            'prompt': 'أكمل الكود لإنشاء Mutex وحماية عدد صحيح:\n\nuse std::sync::Mutex;\n\nfn main() {\n    let m = Mutex::new(5);\n    {\n        let mut num = m',
            'expected_solution': '.lock().unwrap();\n        *num = 6;\n    }\n    println!(\"m = {:?}\", m);',
            'hint': 'Mutex::lock يُرجع MutexGuard التي تنفذ Deref و DerefMut',
            'difficulty': 'beginner',
            'coins_reward': 3
        },
        {
            'id': 'rust-37-mc-2',
            'order': 2,
            'type': 'code_completion',
            'prompt': 'أكمل لقراءة القيمة من Mutex:\n\nuse std::sync::Mutex;\n\nfn main() {\n    let m = Mutex::new(42);\n    let val = m',
            'expected_solution': '.lock().unwrap();\n    println!(\"val = {}\", *val);',
            'hint': 'MutexGuard تنفذ Deref، لذا يمكنك قراءة القيمة ب *',
            'difficulty': 'beginner',
            'coins_reward': 3
        },
        {
            'id': 'rust-37-mc-3',
            'order': 3,
            'type': 'fix_bug',
            'prompt': 'لماذا يسبب الكود التالي panic؟ وكيف تتعامل معه بشكل آمن؟\n\nuse std::sync::Mutex;\n\nfn main() {\n    let m = Mutex::new(0);\n    let _guard = m.lock().unwrap();\n    let _guard2 = m.lock().unwrap();\n}',
            'expected_solution': 'نفس الخيط يحاول قفل Mutex مرتين مما يسبب deadlock (Mutex ليس reentrant). الحل: لا تمسك قفلين في نفس الخيط، أو استخدم std::sync::ReentrantMutex المتاح في بعض الإصدارات.',
            'hint': 'Mutex في Rust ليس reentrant، لا يمكن قفله مرتين من نفس الخيط',
            'difficulty': 'intermediate',
            'coins_reward': 5
        },
        {
            'id': 'rust-37-mc-4',
            'order': 4,
            'type': 'code_completion',
            'prompt': 'أكمل للتعامل مع تسمم القفل (poisoning) بشكل آمن:\n\nuse std::sync::{Mutex, PoisonError};\n\nfn main() {\n    let m = Mutex::new(10);\n    // محاكاة تسمم القفل\n    let _ = std::thread::spawn(move || {\n        let _guard = m.lock().unwrap();\n        panic!(\"خيط انفجر!\");\n    }).join();\n    // تعامل مع القفل المسموم:\n    let val = m',
            'expected_solution': '.lock().unwrap_or_else(|e| e.into_inner());\n    println!(\"القيمة: {}\", *val);',
            'hint': 'PoisonError يسمح باسترجاع القيمة الداخلية عبر into_inner()',
            'difficulty': 'intermediate',
            'coins_reward': 5
        },
        {
            'id': 'rust-37-mc-5',
            'order': 5,
            'type': 'conceptual',
            'prompt': 'لماذا لا يمكن استخدام Rc<T> مع Mutex<T> لمشاركة البيانات بين الخيوط؟',
            'expected_solution': 'لأن Rc لا تطبق Send trait، لذا لا يمكن إرسالها بين الخيوط. حتى مع Mutex الداخلي، Rc نفسها غير آمنة للإرسال. يجب استخدام Arc<T> الذي يستخدم atomic reference counting.',
            'hint': 'Rc لا تستخدم عمليات ذرية (atomic) للعد، Arc تستخدم AtomicUsize',
            'difficulty': 'intermediate',
            'coins_reward': 4
        },
        {
            'id': 'rust-37-mc-6',
            'order': 6,
            'type': 'code_completion',
            'prompt': 'أكمل نمط Arc<Mutex<T>> لمشاركة عداد بين خيوط متعددة:\n\nuse std::sync::{Arc, Mutex};\nuse std::thread;\n\nfn main() {\n    let counter = Arc::new(Mutex::new(0));\n    let mut handles = vec![];\n    for _ in 0..5 {\n        let c = Arc',
            'expected_solution': '::clone(&counter);\n        handles.push(thread::spawn(move || {\n            let mut num = c.lock().unwrap();\n            *num += 1;\n        }));\n    }\n    for h in handles {\n        h.join().unwrap();\n    }\n    println!(\"Result: {}\", *counter.lock().unwrap());',
            'hint': 'Arc::clone يزيد العداد الذري، Mutex::lock يحمي الوصول للبيانات',
            'difficulty': 'intermediate',
            'coins_reward': 5
        },
        {
            'id': 'rust-37-mc-7',
            'order': 7,
            'type': 'fix_bug',
            'prompt': 'ما مشكلة الأداء في الكود التالي؟ كيف تحسنها؟\n\nuse std::sync::{Arc, Mutex};\nuse std::thread;\n\nfn main() {\n    let data = Arc::new(Mutex::new(vec![1, 2, 3]));\n    let mut handles = vec![];\n    for i in 0..10 {\n        let d = Arc::clone(&data);\n        handles.push(thread::spawn(move || {\n            let mut v = d.lock().unwrap();\n            v.push(i);\n        }));\n    }\n}',
            'expected_solution': 'قفل Mutex لمدة طويلة أثناء push في loop يسبب تنافساً عالياً (contention). الحل: تقليل وقت القفل بتنفيذ العمليات خارج القفل، أو استخدام batch processing لتقليل عدد مرات القفل.',
            'hint': 'أبقِ القفل لأقصر وقت ممكن لتقليل contention بين الخيوط',
            'difficulty': 'advanced',
            'coins_reward': 6
        },
        {
            'id': 'rust-37-mc-8',
            'order': 8,
            'type': 'conceptual',
            'prompt': 'متى تفضل RwLock<T> على Mutex<T>؟ وما المخاطر المرتبطة بـ RwLock؟',
            'expected_solution': 'RwLock أفضل عندما تكون القراءات أكثر بكثير من الكتابات، لأنه يسمح بقراء متزامنين. لكنه يحمل مخاطر: starvation للكاتب (إذا كانت القراءات مستمرة)، وأداء أقل من Mutex في حالة contention العالي، وإمكانية deadlock إذا حاولت الترقية من قارئ إلى كاتب.',
            'hint': 'RwLock يسمح بعدة قرّاء أو كاتب واحد في نفس الوقت',
            'difficulty': 'advanced',
            'coins_reward': 6
        }
    ],
    'quiz': {
        'type': 'adaptive',
        'total_questions': 4,
        'questions': [
            {
                'id': 'rust-37-q-1',
                'order': 1,
                'difficulty': 'beginner',
                'question': 'ماذا تُرجع دالة Mutex::lock()؟',
                'options': [
                    'MutexGuard<T> ملفوفة في Result',
                    'إشارة (pointer) إلى T',
                    'قيمة T مباشرة',
                    'قيمة boolean'
                ],
                'correct_index': 0,
                'explanation': 'Mutex::lock تُرجع Result<MutexGuard<T>, PoisonError<T>>، حيث MutexGuard تنفذ Deref و DerefMut للوصول إلى T'
            },
            {
                'id': 'rust-37-q-2',
                'order': 2,
                'difficulty': 'intermediate',
                'question': 'ماذا يحدث عندما يpanic خيط أثناء الاحتفاظ بقفل Mutex؟',
                'options': [
                    'يُسمم (poison) الـ Mutex، وأي محاولة لاحقة لقفله تُرجع Err',
                    'يُحرر القفل تلقائياً وتُفقد القيمة',
                    'يتجاهل Rust الـ panic ويكمل التنفيذ طبيعياً',
                    'يتم قفل الـ Mutex بشكل دائم'
                ],
                'correct_index': 0,
                'explanation': 'عند panic مع MutexGuard نشط، يُسمى Mutex "مسموم". lock() اللاحقة تُرجع PoisonError، لكن يمكن استرجاع القيمة عبر into_inner()'
            },
            {
                'id': 'rust-37-q-3',
                'order': 3,
                'difficulty': 'intermediate',
                'question': 'لماذا يُفضل Arc بدلاً من Rc عند مشاركة Mutex بين خيوط متعددة؟',
                'options': [
                    'لأن Arc تستخدم atomic reference counting وتطبق Send و Sync',
                    'لأن Arc أسرع من Rc في كل الحالات',
                    'لأن Rc لا تعمل مع Mutex أصلاً',
                    'لأن Arc تستهلك ذاكرة أقل'
                ],
                'correct_index': 0,
                'explanation': 'Arc تستخدم AtomicUsize للعد reference مما يجعلها آمنة للخيوط (تطبق Send و Sync)، بينما Rc غير آمنة للاستخدام متعدد الخيوط'
            },
            {
                'id': 'rust-37-q-4',
                'order': 4,
                'difficulty': 'advanced',
                'question': 'في أي سيناريو يكون RwLock أفضل أداءً من Mutex؟',
                'options': [
                    'عندما تكون القراءات أكثر بكثير من الكتابات (read-heavy workload)',
                    'عندما تكون الكتابات أكثر بكثير من القراءات',
                    'RwLock دائماً أسرع من Mutex',
                    'Mutex دائماً أسرع من RwLock'
                ],
                'correct_index': 0,
                'explanation': 'RwLock يسمح بعدة قرّاء متزامنين، مما يزيد الإنتاجية في read-heavy workloads. لكن في write-heavy workloads، Mutex قد يكون أسرع بسبب overhead أقل.'
            }
        ]
    },
    'coins': {
        'challenge_rewards': {
            'rust-37-mc-1': 3,
            'rust-37-mc-2': 3,
            'rust-37-mc-3': 5,
            'rust-37-mc-4': 5,
            'rust-37-mc-5': 4,
            'rust-37-mc-6': 5,
            'rust-37-mc-7': 6,
            'rust-37-mc-8': 6
        },
        'quiz_rewards': {
            'per_correct': 5,
            'bonus_all_correct': 10
        }
    },
    'random_reward': {
        'type': 'coins',
        'amount': 28,
        'description': '28 قطعة نقدية'
    }
}

path = r'C:\Users\HP\Desktop\flutter\DZALG\temp_rust_lesson37.json'
with open(path, 'w', encoding='utf-8') as f:
    json.dump(lesson, f, ensure_ascii=False, indent=2)

# Validate
with open(path, 'r', encoding='utf-8') as f:
    d = json.load(f)
print('Valid JSON OK')
print('Keys:', list(d.keys()))
print('Sections:', len(d['sections']))
print('Micro-challenges:', len(d['micro_challenges']))
print('Quiz questions:', len(d['quiz']['questions']))
print('order_number:', d['order_number'])
print('duration_minutes:', d['duration_minutes'])
print('xp_reward:', d['xp_reward'])
print('Reward type:', d['random_reward']['type'])
print('Reward amount:', d['random_reward']['amount'])
