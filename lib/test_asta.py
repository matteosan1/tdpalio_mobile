class Player:
    def __init__(self, caratteristiche):
        self.caratteristiche = caratteristiche # prontezza, bravura, cattiveria
        self.rapporti = [6] * 17

    def B(self):
        return 0.35*self.caratteristiche[0] + 0.45*self.caratteristiche[1] + 0.2*self.caratteristiche[2]

    def U(self, offerta, cp, icont, max_offerta):
        A = 0.8 + self.rapporti[icont]*0.4
        w_s = self.B()
        w_c = 1 - w_s
        offerta_norm = min(100, offerta/max_offerta*100)
        return (offerta_norm*w_s + cp*w_c)*A

    def V_a(self, budget_medio, cp):
        M = 1.5 - cp
        return budget_medio * self.B()**2 * M
    
class CounterPlayer:
    def __init__(self, caratteristiche):
        self.caratteristiche = caratteristiche # scatto, resistenza, velocità, precisione

    def B(self):
        return 0.35*self.caratteristiche[0] + 0.3*self.caratteristiche[2] + 0.20*self.caratteristiche[1] + 0.15*self.caratteristiche[3]

class SuperPlayer:
    def __init__(self, avvers):
        self.budget = 1000
        self.avvers = avvers

    def budget_f(self, fc, cuffia, fc_a=-1):
        base = 0.4
        D_c = (fc-5)*0.05
        D_d = min(0.25, cuffia*0.01)
        D_a = max(0, (fc_a - fc)*0.04)
        B_perc = base + D_c + D_d + D_a
        return self.budget*B_perc
    
# offertaIniziale = min(budget_contrada, V_a * 0.7)
# rilancio: ad ogni turno di asta, se viene superata, la CPU aumenta l'offerta del 10-15% fino ad arrivare al massimo al suo budget_massimo.

Esempi Pratici di CalcoloImmaginiamo una Contrada con un $\text{TotalWealth} = 10.000 \text{ crediti}$ e una $\% \text{Base} = 40\%$:
Scenario A: Contrada "Disperata" con il BomboloneCavallo: 85/100 ($\Delta_{\text{Cavallo}} = +17,5\%$)Digiuno: 20 anni ($\Delta_{\text{Digiuno}} = +20\%$)
Avversaria: Non corre ($\Delta_{\text{Avversaria}} = 0\%$)$\% B_{\text{max}} = 40\% + 17,5\% + 20\% - 0\% = \mathbf{77.5\%}$$B_{\text{max}} = 7.750 \text{ crediti}$. (La Contrada punta tutto sulla vittoria).Scenario B: Contrada appagata con Brocco e Rivale forteCavallo: 30/100 ($\Delta_{\text{Cavallo}} = -10\%$)Digiuno: 3 anni ($\Delta_{\text{Digiuno}} = +3\%$)Avversaria: Corre con un cavallo da 80/100 ($\Delta_{\text{Avversaria}} = (80 - 30) \times 0.004 = 20\%$)$\% B_{\text{max}} = 40\% - 10\% + 3\% - 20\% = \mathbf{13\%}$ (impostato al minimo limite del 15%)$B_{\text{max}} = 1.500 \text{ crediti}$. (La Contrada risparmia per il Palio di difesa e l'ostacolo).       
    
