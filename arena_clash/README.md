# Arena Clash (protótipo, Godot 4.2+)
Abra a pasta no Godot e pressione F5. Tudo é desenhado por código (sem assets externos).

P1: A/D mover · W pular · S defender · F soco · G chute · H especial · R esquiva
P2: setas · J soco · K chute · L especial · I esquiva
Seleção: confirma com soco, volta com chute. [C] alterna P2 CPU/humano.
Combo: soco, soco, chute (acertando). Revanche: ENTER. ESC: voltar à seleção.


## Android (teste por toque)
O projeto agora inclui controles virtuais na seleção e durante a luta. Use o modo paisagem do aparelho. Para gerar APK: abra no Godot 4.2+ com suporte a exportação Android configurado e use Projeto > Exportar > Android.

## Controle Bluetooth
Emparelhe o controle nas configurações Bluetooth do Android antes de abrir o jogo.
Na tela de seleção, use "CONTROLE BT: ON" para ativar/desativar o suporte.
Mapeamento padrão (layout Xbox): direcional/analógico esquerdo = mover; A = pular;
B = esquiva; X = soco; Y = chute; LB = defesa; RB = especial.
O jogo reconhece até dois dispositivos de controle compatíveis com Android/Godot.
