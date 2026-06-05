import math
import os
import sys
import webbrowser
from threading import Timer
# pyrefly: ignore [missing-import]
from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
# pyrefly: ignore [missing-import]
import numpy as np
# pyrefly: ignore [missing-import]
from scipy.integrate import solve_ivp
import traceback

def resource_path(relative_path):
    """ Get absolute path to resource, works for dev and for PyInstaller """
    try:
        base_path = sys._MEIPASS
    except Exception:
        base_path = os.path.dirname(os.path.abspath(__file__))
    return os.path.normpath(os.path.join(base_path, relative_path))

app = Flask(__name__, static_folder=resource_path('../frontend/build/web'), static_url_path='/')

@app.route('/')
def index():
    return send_from_directory(app.static_folder, 'index.html')

@app.errorhandler(404)
def page_not_found(e):
    return send_from_directory(app.static_folder, 'index.html')

# ── CORS DEFINITIVO ─────────────────────────────────────────────────────────
# Configuración explícita para aceptar peticiones desde cualquier origen
CORS(app,
     resources={r"/api/*": {"origins": "*"}},
     allow_headers=["Content-Type", "Authorization", "Accept"],
     methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
     supports_credentials=False)

@app.after_request
def add_cors_headers(response):
    """Garantizar headers CORS en CADA respuesta, sin excepción."""
    response.headers["Access-Control-Allow-Origin"] = "*"
    response.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization, Accept"
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, DELETE, OPTIONS"
    return response

@app.before_request
def handle_preflight():
    """Responder inmediatamente a las peticiones OPTIONS (preflight de CORS)."""
    from flask import request as req
    if req.method == "OPTIONS":
        from flask import Response
        res = Response()
        res.headers["Access-Control-Allow-Origin"] = "*"
        res.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization, Accept"
        res.headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, DELETE, OPTIONS"
        res.headers["Access-Control-Max-Age"] = "3600"
        return res

# ── DATOS BASE ─────────────────────────────────────────────────────────────
PLAGAS = {
    'cogollero':    {'k': 0.18, 'nombre': 'Gusano cogollero',    'tempOpt': 27, 'humOpt': 70},
    'pulgon':       {'k': 0.24, 'nombre': 'Pulgón',              'tempOpt': 22, 'humOpt': 55},
    'mosca_blanca': {'k': 0.20, 'nombre': 'Mosca blanca',        'tempOpt': 30, 'humOpt': 60},
    'barrenador':   {'k': 0.14, 'nombre': 'Barrenador',          'tempOpt': 25, 'humOpt': 75},
    'trips':        {'k': 0.22, 'nombre': 'Trips',               'tempOpt': 28, 'humOpt': 40},
}

CULTIVOS = {
    'maiz':   {'nombre': 'Maíz',           'KBase': 2500},
    'cana':   {'nombre': 'Caña de azúcar', 'KBase': 4000},
    'trigo':  {'nombre': 'Trigo',          'KBase': 2000},
    'tomate': {'nombre': 'Tomate',         'KBase': 1800},
    'soya':   {'nombre': 'Soya',           'KBase': 2200},
}

# ── FUNCIONES MATEMÁTICAS ──────────────────────────────────────────────────
def factor_ambiental(temp, hum, temp_opt, hum_opt):
    fT = math.exp(-0.005 * (temp - temp_opt)**2)
    fH = math.exp(-0.0008 * (hum - hum_opt)**2)
    return max(0.1, fT * fH)

def series_potencias(P0, k, K, dias):
    # Taylor expansion up to order 3
    a0 = P0
    a1 = k * P0 * (1 - P0 / K)
    a2 = k * a1 * (1 - 2 * P0 / K) - k * a1 * P0 / K
    a3 = (k * a2 * (1 - 2 * P0 / K) - 2 * k * a1 * a1 / K) / 3
    
    t_vals = np.arange(dias + 1)
    p_vals = a0 + a1 * t_vals + a2 * t_vals**2 + a3 * t_vals**3
    
    # Clip to physical bounds
    p_vals = np.clip(p_vals, 0, K * 1.05)
    return list(zip(t_vals.tolist(), p_vals.tolist()))

@app.route('/api/simular', methods=['POST'])
def simular():
    try:
        req = request.get_json()
        
        cultivo_id = req.get('cultivo', 'cana')
        plaga_id   = req.get('plaga', 'barrenador')
        modelo     = req.get('modelo', 'logistico')
        
        temp = float(req.get('temp', 30))
        hum  = float(req.get('hum', 75))
        lluv = float(req.get('lluv', 20))
        P0   = float(req.get('P0', 50))
        K    = float(req.get('K', 4000))
        pest = float(req.get('pest', 0)) / 100.0
        dep  = float(req.get('dep', 10))
        dias = int(req.get('dias', 60))
        
        plaga = PLAGAS.get(plaga_id, PLAGAS['barrenador'])
        cultivo = CULTIVOS.get(cultivo_id, CULTIVOS['cana'])
        
        fAmb = factor_ambiental(temp, hum, plaga['tempOpt'], plaga['humOpt'])
        fLluv = 1 + (lluv - 15) * 0.003
        kEfectivo = plaga['k'] * fAmb * fLluv * (1 - pest)
        efectoDepred = dep * 0.01
        
        kLog = kEfectivo - efectoDepred
        
        data = []
        t_eval = np.linspace(0, dias, int(dias * 2) + 1)  # step 0.5
        
        if modelo == 'exponencial':
            t_vals = np.arange(dias + 1)
            p_vals = P0 * np.exp((kEfectivo - efectoDepred) * t_vals)
            p_vals = np.clip(p_vals, 0, K * 1.2)
            data = list(zip(t_vals.tolist(), p_vals.tolist()))
            
        elif modelo == 'series':
            data = series_potencias(P0, kEfectivo - efectoDepred, K, dias)
            
        elif modelo == 'lotka':
            Q0 = dep
            alpha = kEfectivo
            beta = 0.002
            delta = 0.001
            gamma = 0.1
            
            def lotka_sys(t, y):
                p, q = y
                dpdt = alpha * p - beta * p * q
                dqdt = delta * p * q - gamma * q
                return [dpdt, dqdt]
            
            sol = solve_ivp(lotka_sys, [0, dias], [P0, Q0], t_eval=t_eval, method='RK45')
            p_vals = np.clip(sol.y[0], 0, None)
            data = list(zip(sol.t.tolist(), p_vals.tolist()))
            
        else: # Logistico
            def log_sys(t, y):
                p = y[0]
                return [kLog * p * (1 - p / K)]
            
            sol = solve_ivp(log_sys, [0, dias], [P0], t_eval=t_eval, method='RK45')
            p_vals = np.clip(sol.y[0], 0, None)
            data = list(zip(sol.t.tolist(), p_vals.tolist()))
            
        return jsonify({
            'success': True,
            'data': data,
            'plaga': plaga,
            'cultivo': cultivo,
            'K': K,
            'kEfectivo': kEfectivo,
            'pest': req.get('pest', 0),
            'dep': dep,
            'temp': temp,
            'hum': hum,
            'dias': dias,
            'modelo': modelo,
            'P0': P0
        })
        
    except Exception as e:
        traceback.print_exc()
        return jsonify({'success': False, 'error': str(e)}), 400

@app.route('/api/mi_modelo', methods=['POST'])
def mi_modelo():
    try:
        req = request.get_json()
        ecuacion_str = req.get('ecuacion', 'k * P * (1 - P / K)')
        
        k_val = float(req.get('k', 0.14))
        K_val = float(req.get('K', 4000))
        m_val = float(req.get('m', 0))
        a_val = float(req.get('a', 1))
        b_val = float(req.get('b', 0.5))
        c_val = float(req.get('c', 0.1))
        P0    = float(req.get('P0', 50))
        dias  = int(req.get('dias', 60))
        
        # Validar la ecuación (un poco de seguridad y adaptación al formato de Python)
        # Reemplazar funciones de Math de JS a numpy
        eq_safe = ecuacion_str.replace('Math.log', 'np.log')
        eq_safe = eq_safe.replace('Math.max', 'np.maximum')
        eq_safe = eq_safe.replace('Math.exp', 'np.exp')
        
        # Evaluamos de forma controlada creando un lambda de sympy o eval simple
        # Ya que es local, usaremos un entorno restringido de eval()
        allowed_globals = {'np': np, '__builtins__': {}}
        allowed_locals = {'k': k_val, 'K': K_val, 'm': m_val, 'a': a_val, 'b': b_val, 'c': c_val}
        
        def user_sys(t, y):
            P = max(0, y[0]) # Avoid evaluating negative pop which might crash logs
            allowed_locals['P'] = P
            allowed_locals['t'] = t
            try:
                dP = eval(eq_safe, allowed_globals, allowed_locals)
                return [dP]
            except Exception as e:
                # Fallback to 0 if crash (e.g. log(0))
                return [0]
                
        t_eval = np.linspace(0, dias, int(dias * 2) + 1)
        sol = solve_ivp(user_sys, [0, dias], [P0], t_eval=t_eval, method='RK45')
        p_vals = np.clip(sol.y[0], 0, None)
        data = list(zip(sol.t.tolist(), p_vals.tolist()))
        
        return jsonify({
            'success': True,
            'data': data,
            'dias': dias,
            'K': K_val,
            'ecuacion': ecuacion_str
        })
        
    except Exception as e:
        traceback.print_exc()
        return jsonify({'success': False, 'error': str(e)}), 400

@app.route('/api/barrenador_series', methods=['POST'])
def barrenador_series():
    try:
        req = request.get_json()
        temp = float(req.get('temp', 28))
        hum  = float(req.get('hum', 75))
        lluv = float(req.get('lluv', 30))
        P0   = float(req.get('P0', 50))
        K    = float(req.get('K', 4000))
        dias = int(req.get('dias', 60))

        k0 = 0.14
        tempOpt = 26
        humOpt = 75
        alpha = 0.005
        beta = 0.0008
        gamma = 0.012

        fT = math.exp(-alpha * (temp - tempOpt)**2)
        fH = math.exp(-beta * (hum - humOpt)**2)
        fP = 1.0 / (1.0 + gamma * lluv)
        kEfectivo = max(0.005, k0 * fT * fH * fP)

        # Taylor series coefficients (5 terms)
        C0 = P0
        C1 = kEfectivo * P0 * (1 - P0 / K)
        C2 = (kEfectivo * C1 * (1 - 2*P0/K) - kEfectivo * C1 * P0/K) / 2
        C3 = (kEfectivo * C2 * (1 - 2*P0/K) - 2*kEfectivo * C1*C1/K) / 6
        C4 = (kEfectivo * C3 * (1 - 2*P0/K) - 6*kEfectivo * C1*C2/K) / 24

        data = []
        for t in range(dias + 1):
            val = C0 + C1*t + C2*t**2 + C3*t**3 + C4*t**4
            val = min(K, max(0, val))
            data.append([t, val])

        return jsonify({
            'success': True,
            'data': data,
            'K': K,
            'kEfectivo': kEfectivo,
            'fT': fT, 'fH': fH, 'fP': fP,
            'coefs': {'C0': C0, 'C1': C1, 'C2': C2, 'C3': C3, 'C4': C4},
            'temp': temp, 'hum': hum, 'lluv': lluv,
            'dias': dias, 'P0': P0
        })
    except Exception as e:
        traceback.print_exc()
        return jsonify({'success': False, 'error': str(e)}), 400

if __name__ == '__main__':
    def open_browser():
        webbrowser.open_new("http://127.0.0.1:5000")
    
    # Solo abrir el navegador si no es el proceso de recarga de Flask o si debug está desactivado
    if os.environ.get("WERKZEUG_RUN_MAIN") == "true" or not app.debug:
        Timer(1.2, open_browser).start()

    app.run(host='0.0.0.0', port=5000, debug=True)
