const app = document.getElementById('app');
const programsList = document.getElementById('programsList');
const closeBtn = document.getElementById('closeBtn');
const uiTitle = document.getElementById('uiTitle');
const uiSubtitle = document.getElementById('uiSubtitle');
const uiDirtLabel = document.getElementById('uiDirtLabel');
const uiCloseHint = document.getElementById('uiCloseHint');

const dirtPercent = document.getElementById('dirtPercent');
const dirtBadge = document.getElementById('dirtBadge');
const accountSwitch = document.getElementById('accountSwitch');
const btnCash = document.getElementById('btnCash');
const btnBank = document.getElementById('btnBank');

const washHud = document.getElementById('washHud');
const crosshair = document.getElementById('crosshair');
const hudStage = document.getElementById('hudStage');
const hudStatus = document.getElementById('hudStatus');
const hudPercent = document.getElementById('hudPercent');
const progressBar = document.getElementById('progressBar');
const hudControls = document.getElementById('hudControls');

let selectedAccount = 'cash';
let hudLocale = {
    aiming: 'Spraying vehicle',
    aimAway: 'Aim at the vehicle',
    controls: '[LMB] Spray  •  [X] Finish'
};

function setActiveAccount(acc) {
    selectedAccount = acc;
    btnCash.classList.toggle('active', acc === 'cash');
    btnBank.classList.toggle('active', acc === 'bank');
}

btnCash.addEventListener('click', () => setActiveAccount('cash'));
btnBank.addEventListener('click', () => setActiveAccount('bank'));

function closeMenu() {
    app.classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

function renderPrograms(programs, currency) {
    programsList.innerHTML = '';

    programs.forEach((prog) => {
        const card = document.createElement('div');
        card.className = 'card';

        card.innerHTML = `
            <div class="card-info">
                <div class="card-top">
                    <span class="card-title">${prog.title}</span>
                    ${prog.badge ? `<span class="badge">${prog.badge}</span>` : ''}
                </div>
                <div class="card-desc">${prog.description}</div>
            </div>
            <div class="price">${currency}${prog.price}</div>
        `;

        card.addEventListener('click', () => {
            app.classList.add('hidden');
            fetch(`https://${GetParentResourceName()}/selectProgram`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    programId: prog.id,
                    account: selectedAccount
                })
            });
        });

        programsList.appendChild(card);
    });
}

function updateHudState(percent, aiming, stageText, stageType) {
    hudPercent.textContent = `${percent}%`;
    progressBar.style.width = `${percent}%`;

    if (stageText) {
        hudStage.textContent = stageText;
    }

    hudStage.className = `stage-pill ${stageType || 'water'}`;
    progressBar.className = `progress-fill ${stageType || 'water'}`;

    if (aiming) {
        crosshair.classList.add('active');
        crosshair.classList.toggle('foam', stageType === 'foam');
        hudStatus.classList.add('active');
        hudStatus.textContent = hudLocale.aiming;
    } else {
        crosshair.classList.remove('active', 'foam');
        hudStatus.classList.remove('active');
        hudStatus.textContent = hudLocale.aimAway;
    }
}

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === 'open') {
        if (data.locale) {
            uiTitle.textContent = data.locale.title;
            uiSubtitle.textContent = data.locale.subtitle;
            uiDirtLabel.textContent = data.locale.dirtLabel;
            btnCash.textContent = data.locale.cash;
            btnBank.textContent = data.locale.bank;
            uiCloseHint.textContent = data.locale.closeHint;
        }

        if (data.dirt) {
            dirtPercent.textContent = `${data.dirt.percent}%`;
            dirtBadge.textContent = data.dirt.status;
        }

        const allowed = data.allowedAccounts || ['cash', 'bank'];
        btnCash.style.display = allowed.includes('cash') ? 'inline-block' : 'none';
        btnBank.style.display = allowed.includes('bank') ? 'inline-block' : 'none';
        accountSwitch.style.display = allowed.length > 1 ? 'flex' : 'none';
        setActiveAccount(data.defaultAccount || allowed[0] || 'cash');

        renderPrograms(data.programs || [], data.currency || '$');
        app.classList.remove('hidden');
    }

    if (data.action === 'showHud') {
        if (data.locale) {
            hudLocale = data.locale;
            hudControls.textContent = hudLocale.controls;
        }
        updateHudState(data.percent || 0, data.aiming || false, data.stageText, data.stageType);
        washHud.classList.remove('hidden');
    }

    if (data.action === 'updateHud') {
        updateHudState(data.percent || 0, data.aiming || false, data.stageText, data.stageType);
    }

    if (data.action === 'hideHud') {
        washHud.classList.add('hidden');
    }
});

closeBtn.addEventListener('click', closeMenu);

window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !app.classList.contains('hidden')) {
        closeMenu();
    }
});