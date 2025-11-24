// 随机头像池
const avatars = ['😀', '😎', '🤠', '🐱', '🐶', '🦊', '🐼', '🐨'];
const myAvatar = avatars[Math.floor(Math.random() * avatars.length)];

function send() {
    const input = document.getElementById('txt');
    const txt = input.value.trim();
    if (!txt) {
        input.classList.add('shake');
        setTimeout(() => input.classList.remove('shake'), 300);
        return;
    }


    fetch('/msg', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({txt, avatar: myAvatar})
    })
        .then(() => {
            input.value = '';
            load();
        });
}

function load() {
    fetch('/msg')
        .then(r => r.json())
        .then(arr => {
            const screen = document.getElementById('screen');
            const html = arr.map(m => {
                const avatar = m.avatar || '😀';  // 保险默认值
                const txt = m.txt || '系统消息';
                const isMe = avatar === myAvatar;
                return `
                <div class="bubble ${isMe ? 'me' : ''}">
                    <div class="avatar">${avatar}</div>
                    <div class="content">${txt}</div>
                </div>`;
            }).join('');
            screen.innerHTML = html;
            screen.scrollTop = screen.scrollHeight;
        });
}

function clearAll() {
    if (confirm('确定清空所有消息？')) {
        fetch('/msg', {method: 'DELETE'}).then(() => load());
    }
}

document.getElementById('txt').addEventListener('keydown', e => {
    if (e.key === 'Enter') send();
});

// 首次加载
load();