"""Check every agent number in Module 5 with the real EscalationAgent.p_weed()."""
from src.agents.escalation_agent import EscalationAgent
from src.agents.evidence import Evidence

agent = EscalationAgent(sources=[])


def P(*answers, weights=None):
    a = EscalationAgent(sources=[], weights=weights) if weights else agent
    return a.p_weed([Evidence(s, v, c, 0, "") for s, v, c in answers])


R = ("row_rule", "weed", 0.6)
cases = {
    "row rule alone (weed, its fixed 0.6)": [R],
    "Qwen alone, certain weed": [("qwen_vlm", "weed", 1.0)],
    "Clef + Qwen, both certain weed": [("clef_flash", "weed", 1.0), ("qwen_vlm", "weed", 1.0)],
    "Clef + Qwen, both 0.9 weed": [("clef_flash", "weed", 0.9), ("qwen_vlm", "weed", 0.9)],
    "row + Clef 0.9 (before Qwen)": [R, ("clef_flash", "weed", 0.9)],
    "row + Clef 0.9 + Qwen 0.9": [R, ("clef_flash", "weed", 0.9), ("qwen_vlm", "weed", 0.9)],
    "row + Clef certain (before Qwen)": [R, ("clef_flash", "weed", 1.0)],
    "Clef weed 1.0, Qwen crop 1.0 (disagree)": [("clef_flash", "weed", 1.0), ("qwen_vlm", "crop", 1.0)],
    "Clef + Qwen, both certain crop": [("clef_flash", "crop", 1.0), ("qwen_vlm", "crop", 1.0)],
    "row crop + Clef crop certain (before Qwen)": [("row_rule", "crop", 0.6), ("clef_flash", "crop", 1.0)],
    "Qwen weed at stated 0.5": [("qwen_vlm", "weed", 0.5)],
}
for name, ev in cases.items():
    print(f"{name:45s} P(weed) = {P(*ev):.3f}")
cf = {"row_rule": 0.65, "clef_flash": 0.70, "qwen_vlm": 0.60}  # Qwen 12/20 on Cloudflare
print("Cloudflare weight 0.60: all three certain weed  P =",
      round(P(R, ("clef_flash", "weed", 1.0), ("qwen_vlm", "weed", 1.0), weights=cf), 3))
# r = 0.5 + (2a - 1)(c - 0.5) identity
for a in (0.65, 0.7, 0.8):
    for c in (0.5, 0.9, 1.0):
        r1 = a * c + (1 - a) * (1 - c)
        r2 = 0.5 + (2 * a - 1) * (c - 0.5)
        assert abs(r1 - r2) < 1e-12
print("identity r = 0.5 + (2a-1)(c-0.5) holds")
