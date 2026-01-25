const app = document.getElementById('app');
const playerName = document.getElementById('playerName');
const cashBalance = document.getElementById('cashBalance');
const bankBalance = document.getElementById('bankBalance');
const closeButton = document.getElementById('closeButton');
const depositButton = document.getElementById('depositButton');
const withdrawButton = document.getElementById('withdrawButton');
const depositAmount = document.getElementById('depositAmount');
const withdrawAmount = document.getElementById('withdrawAmount');

const formatCurrency = (value) => {
    return new Intl.NumberFormat('de-DE', {
        style: 'currency',
        currency: 'USD',
        maximumFractionDigits: 0,
    }).format(value || 0);
};

const setBalances = (payload) => {
    if (!payload) {
        return;
    }

    playerName.textContent = payload.name || 'Spielername';
    cashBalance.textContent = formatCurrency(payload.cash);
    bankBalance.textContent = formatCurrency(payload.bank);
};

const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'sunlite_banking';

const post = (action, data = {}) => {
    fetch(`https://${resourceName}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify(data),
    }).catch(() => {});
};

const requestUpdate = async () => {
    const response = await fetch(`https://${resourceName}/requestUpdate`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({}),
    });

    if (response.ok) {
        const payload = await response.json();
        setBalances(payload);
    }
};

window.addEventListener('message', (event) => {
    const { action, payload } = event.data;

    if (action === 'open') {
        app.classList.add('visible');
        setBalances(payload);
        requestUpdate();
    }

    if (action === 'close') {
        app.classList.remove('visible');
    }

    if (action === 'update') {
        setBalances(payload);
    }
});

closeButton.addEventListener('click', () => {
    post('close');
});

depositButton.addEventListener('click', () => {
    const amount = Number(depositAmount.value);
    if (!amount) {
        return;
    }
    post('deposit', { amount });
    depositAmount.value = '';
});

withdrawButton.addEventListener('click', () => {
    const amount = Number(withdrawAmount.value);
    if (!amount) {
        return;
    }
    post('withdraw', { amount });
    withdrawAmount.value = '';
});

window.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
        post('close');
    }
});
