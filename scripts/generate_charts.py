# -*- coding: utf-8 -*-
"""Genere les visualisations utilisees dans les livrables de synthese RH DataLendo (matplotlib), a partir des resultats des requetes SQL."""
import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.font_manager as fm
import os

OUT = '../charts'
os.makedirs(OUT, exist_ok=True)

# ---- palette "Slate & Cuivre" ----
BLUE = '#4a6483'                # slate mid - fill principal (barres pleine serie)
BLUE_LIGHT = '#a9bbc9'          # slate clair - barres de contexte / non surlignees
BLUE_ORDINAL_LOW = '#b7c6d2'    # ramp slate - etape claire (Faible)
BLUE_ORDINAL_MID = '#6e8ca3'    # ramp slate - etape mediane (Moyen)
BLUE_ORDINAL_HIGH = '#2b3a4a'   # ramp slate - etape foncee (Eleve)
ORANGE = '#c0663a'              # cuivre - accent chaud (2e categorie binaire)
GRAY_MUTED = '#c7beb2'
GRAY_FILL = '#e8e3dc'
GOOD = '#4c7a4c'
CRITICAL = '#a6432f'
INK_PRIMARY = '#211c18'
INK_SECONDARY = '#5c534b'
INK_MUTED = '#8c8177'
SURFACE = '#faf9f7'
GRIDLINE = '#e8e3dc'
BASELINE = '#c7beb2'

plt.rcParams['font.family'] = 'Segoe UI'
plt.rcParams['text.color'] = INK_PRIMARY
plt.rcParams['axes.edgecolor'] = BASELINE
plt.rcParams['axes.labelcolor'] = INK_SECONDARY
plt.rcParams['xtick.color'] = INK_MUTED
plt.rcParams['ytick.color'] = INK_MUTED
plt.rcParams['figure.facecolor'] = SURFACE
plt.rcParams['axes.facecolor'] = SURFACE
plt.rcParams['savefig.facecolor'] = SURFACE

def style_ax(ax, hide_x=False):
    for spine in ['top', 'right', 'left']:
        ax.spines[spine].set_visible(False)
    ax.spines['bottom'].set_color(BASELINE)
    ax.tick_params(left=False)
    if hide_x:
        ax.spines['bottom'].set_visible(False)
        ax.tick_params(bottom=False, labelbottom=False)

# ============================================================
# 1. Turnover par departement
# ============================================================
df = pd.read_csv('../results/Q3.csv').sort_values('taux_turnover_pct')
fig, ax = plt.subplots(figsize=(9, 5.2))
colors = [BLUE_LIGHT] * len(df)
colors[-1] = CRITICAL   # plus eleve
colors[0] = GOOD        # plus bas
bars = ax.barh(df['nom_departement'], df['taux_turnover_pct'], color=colors, height=0.62)
for bar, val in zip(bars, df['taux_turnover_pct']):
    ax.text(val + 0.3, bar.get_y() + bar.get_height()/2, f"{val:.1f}%",
            va='center', ha='left', fontsize=10.5, color=INK_PRIMARY)
ax.set_xlim(0, max(df['taux_turnover_pct']) + 3)
ax.set_xlabel('Taux de turnover (%)')
style_ax(ax)
ax.xaxis.grid(True, color=GRIDLINE, linewidth=0.8)
ax.set_axisbelow(True)
plt.title('Turnover par département', loc='left', fontsize=15, fontweight='bold', color=INK_PRIMARY, pad=14)
plt.tight_layout()
plt.savefig(f'{OUT}/turnover_departement.png', dpi=200)
plt.close()

# ============================================================
# 2. Salaire moyen par departement
# ============================================================
df = pd.read_csv('../results/Q4.csv').sort_values('salaire_moyen')
fig, ax = plt.subplots(figsize=(9, 5.2))
bars = ax.barh(df['nom_departement'], df['salaire_moyen'], color=BLUE, height=0.62)
for bar, val in zip(bars, df['salaire_moyen']):
    ax.text(val + 30, bar.get_y() + bar.get_height()/2, f"{val:,.0f} €".replace(',', ' '),
            va='center', ha='left', fontsize=10.5, color=INK_PRIMARY)
ax.set_xlim(0, max(df['salaire_moyen']) + 400)
ax.set_xlabel('Salaire moyen (€)')
style_ax(ax)
ax.xaxis.grid(True, color=GRIDLINE, linewidth=0.8)
ax.set_axisbelow(True)
plt.title('Salaire moyen par département (employés actifs)', loc='left', fontsize=15, fontweight='bold', color=INK_PRIMARY, pad=14)
plt.tight_layout()
plt.savefig(f'{OUT}/salaire_departement.png', dpi=200)
plt.close()

# ============================================================
# 3. Retention par cohorte d'embauche
# ============================================================
df = pd.read_csv('../results/Q9.csv')
fig, ax = plt.subplots(figsize=(9, 4.6))
ax.plot(df['cohorte_embauche'].astype(str), df['taux_retention_pct'], color=BLUE, linewidth=2.5,
        marker='o', markersize=7, markerfacecolor=BLUE, markeredgecolor=SURFACE, markeredgewidth=1.5)
for x, y in zip(df['cohorte_embauche'].astype(str), df['taux_retention_pct']):
    ax.text(x, y + 1.4, f"{y:.1f}%", ha='center', fontsize=10.5, color=INK_PRIMARY)
ax.set_ylim(75, 95)
ax.set_ylabel('Taux de retention (%)')
style_ax(ax)
ax.yaxis.grid(True, color=GRIDLINE, linewidth=0.8)
ax.set_axisbelow(True)
plt.title('Rétention par cohorte d\'embauche', loc='left', fontsize=15, fontweight='bold', color=INK_PRIMARY, pad=14)
plt.tight_layout()
plt.savefig(f'{OUT}/retention_cohorte.png', dpi=200)
plt.close()

# ============================================================
# 4. Performance moyenne par departement (echelle zoomee)
# ============================================================
df = pd.read_csv('../results/Q6.csv').sort_values('score_moyen')
fig, ax = plt.subplots(figsize=(9, 5.2))
bars = ax.barh(df['nom_departement'], df['score_moyen'], color=BLUE_LIGHT, height=0.62, left=73)
for bar, val in zip(bars, df['score_moyen']):
    ax.text(val + 0.03, bar.get_y() + bar.get_height()/2, f"{val:.1f}",
            va='center', ha='left', fontsize=10.5, color=INK_PRIMARY)
ax.set_xlim(73, 75.3)
ax.set_xlabel('Score moyen (échelle 73-75, sur un total possible de 100)')
style_ax(ax)
ax.xaxis.grid(True, color=GRIDLINE, linewidth=0.8)
ax.set_axisbelow(True)
plt.title('Score de performance moyen par département', loc='left', fontsize=15, fontweight='bold', color=INK_PRIMARY, pad=14)
plt.tight_layout()
plt.savefig(f'{OUT}/performance_departement.png', dpi=200)
plt.close()

# ============================================================
# 5. Segmentation performance (tertiles) - donut
# ============================================================
df = pd.read_csv('../results/Q14.csv')
colors_map = {'Faible': BLUE_ORDINAL_LOW, 'Moyen': BLUE_ORDINAL_MID, 'Eleve': BLUE_ORDINAL_HIGH}
labels_map = {'Faible': 'Faible', 'Moyen': 'Moyen', 'Eleve': 'Élevé'}
order = ['Faible', 'Moyen', 'Eleve']
df = df.set_index('niveau_performance').loc[order].reset_index()
fig, ax = plt.subplots(figsize=(6.5, 5.5))
wedges, _ = ax.pie(df['nb_employes'], colors=[colors_map[n] for n in df['niveau_performance']],
                    startangle=90, counterclock=False, wedgeprops=dict(width=0.42, edgecolor=SURFACE, linewidth=3))
import math
for w, label, val, pct in zip(wedges, df['niveau_performance'], df['nb_employes'], df['proportion_pct']):
    ang = (w.theta2 + w.theta1) / 2
    x = 0.78 * math.cos(math.radians(ang))
    y = 0.78 * math.sin(math.radians(ang))
    ax.text(x, y, f"{labels_map[label]}\n{val} ({pct:.0f}%)", ha='center', va='center', fontsize=11, color='white', fontweight='bold')
ax.set_title('Segmentation des employés par performance\n(tertiles du score moyen)', fontsize=14, fontweight='bold', color=INK_PRIMARY, pad=10, loc='left')
plt.tight_layout()
plt.savefig(f'{OUT}/segmentation_performance.png', dpi=200)
plt.close()

# ============================================================
# 6. Nature des departs (volontaire vs involontaire) - donut
# ============================================================
df = pd.read_csv('../results/Q11.csv')
colors_map2 = {'involontaire': BLUE, 'volontaire': ORANGE}
fig, ax = plt.subplots(figsize=(6.5, 5.5))
wedges, _ = ax.pie(df['nb_departs'], colors=[colors_map2[t] for t in df['type_depart']],
                    startangle=90, counterclock=False, wedgeprops=dict(width=0.42, edgecolor=SURFACE, linewidth=3))
for w, label, val, pct in zip(wedges, df['type_depart'], df['nb_departs'], df['proportion_pct']):
    ang = (w.theta2 + w.theta1) / 2
    import math
    x = 0.78 * math.cos(math.radians(ang))
    y = 0.78 * math.sin(math.radians(ang))
    ax.text(x, y, f"{label.capitalize()}\n{val} ({pct:.1f}%)", ha='center', va='center', fontsize=11, color='white', fontweight='bold')
ax.set_title('Nature des départs (200 au total)', fontsize=14, fontweight='bold', color=INK_PRIMARY, pad=10, loc='left')
plt.tight_layout()
plt.savefig(f'{OUT}/nature_departs.png', dpi=200)
plt.close()

# ============================================================
# 7. Recrutement par departement (embauches totales)
# ============================================================
df = pd.read_csv('../results/Q10.csv').sort_values('nb_embauches_total')
fig, ax = plt.subplots(figsize=(9, 5.2))
bars = ax.barh(df['nom_departement'], df['nb_embauches_total'], color=BLUE, height=0.62)
for bar, val in zip(bars, df['nb_embauches_total']):
    ax.text(val + 2, bar.get_y() + bar.get_height()/2, f"{val}",
            va='center', ha='left', fontsize=10.5, color=INK_PRIMARY)
ax.set_xlim(0, max(df['nb_embauches_total']) + 20)
ax.set_xlabel('Embauches historiques (nombre)')
style_ax(ax)
ax.xaxis.grid(True, color=GRIDLINE, linewidth=0.8)
ax.set_axisbelow(True)
plt.title('Volume de recrutement par département (2019-2023)', loc='left', fontsize=15, fontweight='bold', color=INK_PRIMARY, pad=14)
plt.tight_layout()
plt.savefig(f'{OUT}/recrutement_departement.png', dpi=200)
plt.close()

print("Graphiques generes dans", OUT)
print(os.listdir(OUT))
