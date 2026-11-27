<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <title>Mon Carnet Muscu</title>
    <style>
        :root {
            --bg: #121212;
            --card: #1e1e1e;
            --primary: #3b82f6;
            --text: #f3f4f6;
            --muted: #9ca3af;
            --danger: #ef4444;
        }
        * { box-sizing: border-box; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
        body { background-color: var(--bg); color: var(--text); margin: 0; padding: 16px; padding-bottom: 80px; }
        h1 { font-size: 1.5rem; margin-bottom: 16px; text-align: center; }
        
        .card { background: var(--card); padding: 16px; border-radius: 12px; margin-bottom: 16px; box-shadow: 0 4px 6px rgba(0,0,0,0.3); }
        
        /* Formulaire */
        .form-group { margin-bottom: 12px; }
        label { display: block; font-size: 0.85rem; color: var(--muted); margin-bottom: 4px; }
        input { width: 100%; padding: 12px; border-radius: 8px; border: 1px solid #333; background: #2a2a2a; color: white; font-size: 1rem; }
        .row { display: flex; gap: 10px; }
        .row > div { flex: 1; }
        
        button { width: 100%; padding: 14px; border: none; border-radius: 8px; background: var(--primary); color: white; font-size: 1rem; font-weight: bold; cursor: pointer; margin-top: 8px; }
        button:active { opacity: 0.8; }
        
        /* Chrono */
        .timer-box { display: flex; justify-content: space-between; align-items: center; }
        .timer-display { font-size: 1.5rem; font-weight: bold; font-variant-numeric: tabular-nums; }
        .timer-btns { display: flex; gap: 8px; }
        .timer-btns button { width: auto; padding: 8px 14px; margin: 0; font-size: 0.9rem; background: #333; }

        /* Historique */
        .log-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid #2e2e2e; }
        .log-item:last-child { border-bottom: none; }
        .log-title { font-weight: bold; font-size: 1.05rem; }
        .log-details { color: var(--primary); font-weight: 600; margin-top: 2px; }
        .log-date { font-size: 0.75rem; color: var(--muted); }
        .delete-btn { background: transparent; color: var(--danger); width: auto; padding: 8px; margin: 0; font-size: 1.2rem; }
        
        .export-btn { background: #2a2a2a; color: var(--muted); font-size: 0.85rem; margin-top: 20px; }
    </style>
</head>
<body>

    <h1>🏋️ Mon Carnet Muscu</h1>

    <!-- Chronomètre de repos -->
    <div class="card timer-box">
        <div>
            <div style="font-size: 0.8rem; color: var(--muted);">Repos</div>
            <div class="timer-display" id="timer">01:30</div>
        </div>
        <div class="timer-btns">
            <button onclick="startTimer(60)">1m</button>
            <button onclick="startTimer(90)">1m30</button>
            <button onclick="startTimer(120)">2m</button>
            <button onclick="stopTimer()" style="color: var(--danger);">Stop</button>
        </div>
    </div>

    <!-- Formulaire d'ajout -->
    <div class="card">
        <div class="form-group">
            <label>Exercice</label>
            <input type="text" id="exercise" list="exercise-list" placeholder="Ex: Développé couché">
            <datalist id="exercise-list">
                <option value="Développé couché">
                <option value="Squat">
                <option value="Soulevé de terre">
                <option value="Tractions">
                <option value="Développé militaire">
                <option value="Rowing barre">
            </datalist>
        </div>
        <div class="row">
            <div class="form-group">
                <label>Poids (kg / lbs)</label>
                <input type="number" id="weight" step="0.5" inputmode="decimal" placeholder="60">
            </div>
            <div class="form-group">
                <label>Répétitions</label>
                <input type="number" id="reps" inputmode="numeric" placeholder="10">
            </div>
        </div>
        <button onclick="addEntry()">+ Enregistrer la série</button>
    </div>

    <!-- Historique -->
    <div class="card">
        <div style="font-weight: bold; margin-bottom: 10px;">Séries récentes</div>
        <div id="history"></div>
    </div>

    <button class="export-btn" onclick="exportCSV()">📥 Exporter mes données (CSV)</button>

    <script>
        let logs = JSON.parse(localStorage.getItem('workoutLogs')) || [];
        let timerInterval;

        function renderLogs() {
            const historyDiv = document.getElementById('history');
            if (logs.length === 0) {
                historyDiv.innerHTML = '<div style="color: var(--muted); text-align: center; padding: 10px;">Aucune série enregistrée.</div>';
                return;
            }
            historyDiv.innerHTML = logs.map((log, index) => `
                <div class="log-item">
                    <div>
                        <div class="log-title">${log.exercise}</div>
                        <div class="log-details">${log.weight} × ${log.reps} reps</div>
                        <div class="log-date">${log.date}</div>
                    </div>
                    <button class="delete-btn" onclick="deleteEntry(${index})">✕</button>
                </div>
            `).join('');
        }

        function addEntry() {
            const exercise = document.getElementById('exercise').value.trim();
            const weight = document.getElementById('weight').value;
            const reps = document.getElementById('reps').value;

            if (!exercise || !weight || !reps) {
                alert("Remplis tous les champs !");
                return;
            }

            const now = new Date();
            const dateStr = now.toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit' }) + ' à ' + now.toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' });

            logs.unshift({ exercise, weight, reps, date: dateStr });
            localStorage.setItem('workoutLogs', JSON.stringify(logs));
            
            document.getElementById('reps').value = '';
            renderLogs();
        }

        function deleteEntry(index) {
            if(confirm("Supprimer cette série ?")) {
                logs.splice(index, 1);
                localStorage.setItem('workoutLogs', JSON.stringify(logs));
                renderLogs();
            }
        }

        function startTimer(seconds) {
            clearInterval(timerInterval);
            let remaining = seconds;
            updateTimerDisplay(remaining);
            timerInterval = setInterval(() => {
                remaining--;
                updateTimerDisplay(remaining);
                if (remaining <= 0) {
                    clearInterval(timerInterval);
                    if (navigator.vibrate) navigator.vibrate([200, 100, 200]);
                }
            }, 1000);
        }

        function stopTimer() {
            clearInterval(timerInterval);
            document.getElementById('timer').innerText = "00:00";
        }

        function updateTimerDisplay(sec) {
            const m = Math.floor(sec / 60).toString().padStart(2, '0');
            const s = (sec % 60).toString().padStart(2, '0');
            document.getElementById('timer').innerText = `${m}:${s}`;
        }

        function exportCSV() {
            let csv = "Date,Exercice,Poids,Repetitions\n";
            logs.forEach(l => {
                csv += `"${l.date}","${l.exercise}",${l.weight},${l.reps}\n`;
            });
            const blob = new Blob([csv], { type: 'text/csv' });
            const url = window.URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.setAttribute('href', url);
            a.setAttribute('download', 'entrainement.csv');
            a.click();
        }

        renderLogs();
    </script>
</body>
</html>
