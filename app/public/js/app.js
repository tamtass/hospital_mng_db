// ── Navigation ─────────────────────────────────────────────────────────────
function show(page, link) {
    document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
    document.querySelectorAll('.sidebar nav a').forEach(a => a.classList.remove('active'));
    document.getElementById('page-' + page).classList.add('active');
    if (link) link.classList.add('active');
    loaders[page]?.();
}

const loaders = {
    dashboard:    loadDashboard,
    patients:     loadPatients,
    doctors:      loadDoctors,
    appointments: loadAppointments,
    departments:  loadDepartments,
    medications:  loadMedications,
};

// ── Helpers ─────────────────────────────────────────────────────────────────
const api = path => fetch(path).then(r => r.json());

function statusBadge(s) {
    const m = { Completed:'green', Scheduled:'blue', Cancelled:'gray', 'No-Show':'orange' };
    return `<span class="badge badge-${m[s]||'gray'}">${s}</span>`;
}
function stockBadge(s) {
    const m = { 'OUT OF STOCK':'red', 'CRITICAL':'red', 'LOW':'orange', 'ADEQUATE':'green' };
    return `<span class="badge badge-${m[s]||'gray'}">${s}</span>`;
}
function riskBadge(r) {
    const m = { 'HIGH RISK':'red', 'MEDIUM-HIGH RISK':'orange', 'MEDIUM RISK':'orange',
                'MEDIUM RISK (Age)':'orange', 'LOW RISK':'green' };
    return `<span class="badge badge-${m[r]||'gray'}">${r||'—'}</span>`;
}
function fmt(dt) {
    if (!dt) return '—';
    return new Date(dt).toLocaleString('en-GB', { dateStyle:'medium', timeStyle:'short' });
}
function money(n) { return n != null ? '$' + Number(n).toLocaleString('en', {minimumFractionDigits:2}) : '—'; }

// ── Dashboard ────────────────────────────────────────────────────────────────
async function loadDashboard() {
    const { stats, recentAppointments } = await api('/api/dashboard');
    document.getElementById('s-patients').textContent  = stats.totalPatients;
    document.getElementById('s-doctors').textContent   = stats.totalDoctors;
    document.getElementById('s-today').textContent     = stats.todayAppointments;
    document.getElementById('s-unpaid').textContent    = stats.unpaidInvoices;
    document.getElementById('s-lowstock').textContent  = stats.lowStockMeds;

    document.getElementById('recent-tbody').innerHTML =
        recentAppointments.map(a => `
            <tr>
                <td>${a.Appt_ID}</td>
                <td>${a.Patient}</td>
                <td>${a.Doctor}</td>
                <td>${fmt(a.Appt_Date)}</td>
                <td>${statusBadge(a.Status)}</td>
            </tr>`).join('');
}

// ── Patients ─────────────────────────────────────────────────────────────────
async function loadPatients() {
    const search = document.getElementById('pt-search')?.value || '';
    const blood  = document.getElementById('pt-blood')?.value  || '';
    const ins    = document.getElementById('pt-ins')?.value    || '';

    const params = new URLSearchParams();
    if (search) params.set('search', search);
    if (blood)  params.set('blood',  blood);
    if (ins)    params.set('insurance', ins);

    const data = await api('/api/patients?' + params);
    document.getElementById('pt-tbody').innerHTML =
        data.map(p => `
            <tr>
                <td>${p.Patient_ID}</td>
                <td>${p.Full_Name}</td>
                <td>${p.Age}</td>
                <td>${p.Gender}</td>
                <td>${p.Blood_Type || '—'}</td>
                <td>${p.Contact_Number || '—'}</td>
                <td>${p.Insurance_Policy_No
                    ? `<span class="badge badge-green">Yes</span>`
                    : `<span class="badge badge-gray">No</span>`}</td>
                <td>${p.Total_Appointments}</td>
            </tr>`).join('');
}

// ── Doctors ──────────────────────────────────────────────────────────────────
async function loadDoctors() {
    const data = await api('/api/doctors');
    document.getElementById('dr-tbody').innerHTML =
        data.map(d => `
            <tr>
                <td>${d.Doctor_ID}</td>
                <td>${d.Doctor_Name}</td>
                <td>${d.Specialization}</td>
                <td>${d.Dept_Name}</td>
                <td><strong>${d.Total_Appointments}</strong></td>
                <td><span class="badge badge-green">${d.Completed}</span></td>
                <td><span class="badge badge-blue">${d.Scheduled}</span></td>
                <td><span class="badge badge-gray">${d.Cancelled}</span></td>
            </tr>`).join('');
}

// ── Appointments ─────────────────────────────────────────────────────────────
async function loadAppointments() {
    const data = await api('/api/appointments');
    document.getElementById('ap-tbody').innerHTML =
        data.map(a => `
            <tr>
                <td>${a.Appt_ID}</td>
                <td>${a.Patient}</td>
                <td>${a.Doctor}</td>
                <td>${a.Dept_Name}</td>
                <td>${fmt(a.Appt_Date)}</td>
                <td>${statusBadge(a.Status)}</td>
                <td>${a.Room_Number || '—'}</td>
            </tr>`).join('');
}

// ── Departments ───────────────────────────────────────────────────────────────
async function loadDepartments() {
    const data = await api('/api/departments');
    document.getElementById('dep-tbody').innerHTML =
        data.map(d => `
            <tr>
                <td>${d.Dept_Name}</td>
                <td>${d.Location}</td>
                <td>${money(d.Budget)}</td>
                <td>${d.Head_Doctor || '—'}</td>
                <td>${d.Doctor_Count}</td>
                <td>${d.Room_Count}</td>
                <td>${d.Appointment_Count}</td>
            </tr>`).join('');
}

// ── Medications ───────────────────────────────────────────────────────────────
async function loadMedications() {
    const data = await api('/api/medications');
    document.getElementById('med-tbody').innerHTML =
        data.map(m => `
            <tr>
                <td>${m.Med_ID}</td>
                <td>${m.Med_Name}</td>
                <td>${m.Category}</td>
                <td>${m.Manufacturer}</td>
                <td>${money(m.Unit_Cost)}</td>
                <td>${m.Stock_Level}</td>
                <td>${m.Expiry_Date ? m.Expiry_Date.substring(0,10) : '—'}</td>
                <td>${stockBadge(m.Stock_Status)}</td>
                <td><span class="badge ${m.Expiry_Status==='OK'?'badge-green':m.Expiry_Status==='EXPIRED'?'badge-red':'badge-orange'}">${m.Expiry_Status}</span></td>
            </tr>`).join('');
}

// ── Reports ───────────────────────────────────────────────────────────────────
async function loadReport(type) {
    const out = document.getElementById('report-output');
    out.innerHTML = '<em style="color:#888">Loading…</em>';

    if (type === 'staff') {
        const data = await api('/api/reports/staff-hierarchy');
        out.innerHTML = '<h5>Staff Hierarchy</h5><div class="hierarchy-tree">' +
            data.map(s => {
                const lvl = s.Hierarchy_Level;
                return `<div class="lvl-${Math.min(lvl,3)}">${s.Staff_Name} &nbsp;
                    <span style="color:#9ca3af;font-size:.8rem">${s.Role}${s.Dept_Name ? ' · ' + s.Dept_Name : ''}</span></div>`;
            }).join('') + '</div>';

    } else if (type === 'risk') {
        const data = await api('/api/reports/patient-risk');
        out.innerHTML = '<h5>Patient Risk Classification</h5>' +
            '<table><thead><tr><th>Patient</th><th>Age</th><th>Blood Type</th><th>Last Severity</th><th>Risk Level</th></tr></thead><tbody>' +
            data.map(p => `<tr>
                <td>${p.Patient_Name}</td>
                <td>${p.Age}</td>
                <td>${p.Blood_Type || '—'}</td>
                <td>${p.Severity || '—'}</td>
                <td>${riskBadge(p.Risk_Level)}</td>
            </tr>`).join('') + '</tbody></table>';

    } else if (type === 'overdue') {
        const data = await api('/api/reports/overdue-invoices');
        out.innerHTML = '<h5>Overdue Unpaid Invoices</h5>' +
            (data.length === 0
                ? '<p style="color:#22c55e">No overdue invoices. ✓</p>'
                : '<table><thead><tr><th>Patient</th><th>Phone</th><th>Overdue Invoices</th><th>Total Owed</th></tr></thead><tbody>' +
                  data.map(p => `<tr>
                    <td>${p.Patient_Name}</td>
                    <td>${p.Contact_Number || '—'}</td>
                    <td>${p.Overdue_Count}</td>
                    <td style="color:#dc2626;font-weight:700">${money(p.Total_Overdue)}</td>
                  </tr>`).join('') + '</tbody></table>');
    }
}

// ── Modals ────────────────────────────────────────────────────────────────────
function openPatientModal() { document.getElementById('modal-patient').classList.add('open'); }
function openApptModal()    { document.getElementById('modal-appt').classList.add('open'); }
function closeModal(id)     { document.getElementById(id).classList.remove('open'); }

async function submitPatient() {
    const body = {
        First_Name:          document.getElementById('p-fn').value.trim(),
        Last_Name:           document.getElementById('p-ln').value.trim(),
        DOB:                 document.getElementById('p-dob').value,
        Gender:              document.getElementById('p-gender').value,
        Blood_Type:          document.getElementById('p-blood').value,
        Contact_Number:      document.getElementById('p-phone').value.trim(),
        Address:             document.getElementById('p-addr').value.trim(),
        Insurance_Policy_No: document.getElementById('p-ins').value.trim(),
    };
    if (!body.First_Name || !body.Last_Name || !body.DOB) {
        alert('First name, last name and date of birth are required.');
        return;
    }
    const res = await fetch('/api/patients', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
    });
    if (res.ok) {
        closeModal('modal-patient');
        loadPatients();
    } else {
        const e = await res.json();
        alert('Error: ' + e.error);
    }
}

async function submitAppt() {
    const body = {
        PatientID: document.getElementById('a-pid').value,
        DoctorID:  document.getElementById('a-did').value,
        ApptDate:  document.getElementById('a-date').value,
        Notes:     document.getElementById('a-notes').value.trim(),
    };
    if (!body.PatientID || !body.DoctorID || !body.ApptDate) {
        alert('Patient ID, Doctor ID and date are required.');
        return;
    }
    const res = await fetch('/api/appointments', {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body)
    });
    if (res.ok) {
        closeModal('modal-appt');
        loadAppointments();
    } else {
        const e = await res.json();
        alert('Error: ' + e.error);
    }
}

// ── Boot ──────────────────────────────────────────────────────────────────────
loadDashboard();
