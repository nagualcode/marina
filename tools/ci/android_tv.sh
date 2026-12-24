#!/bin/bash
# Prepara a compilação com Gradle, que é a que o Godot pede para o jogo aparecer na tela inicial do Android TV
# (opção "Show In Android Tv" das exportações "Android (celular e TV)" e "Android Play AAB").
# Instala o modelo de projeto Android do Godot em res://android (que não entra no repositório) e põe nele o que
# as opções de exportação não cobrem: a faixa do lançador da TV, o aviso de que tela de toque não é obrigatória e o
# pedido de 60 quadros por segundo às telas de 90 e 120 Hz (sem ele o jogo pularia e repetiria quadros).
#
#   tools/ci/android_tv.sh [caminho/do/android_source.zip]
#
# Sem argumento, usa o modelo que o Godot baixou junto com os outros modelos de exportação.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
versao="${GODOT_MODELO:-4.8.stable}"
modelo="${1:-$HOME/.local/share/godot/export_templates/$versao/android_source.zip}"
[ -f "$modelo" ] || { echo "Falta o modelo $modelo: baixe os modelos de exportação do Godot $versao" >&2; exit 1; }

rm -rf android
mkdir -p android/build
echo "$versao" > android/.build_version
echo > android/build/.gdignore
unzip -q "$modelo" -d android/build
chmod +x android/build/gradlew

mkdir -p android/build/res/drawable-xhdpi android/build/res/drawable-xxxhdpi
cp tools/ci/tv/banner_320x180.png android/build/res/drawable-xhdpi/tv_banner.png
cp tools/ci/tv/banner_640x360.png android/build/res/drawable-xxxhdpi/tv_banner.png
manifesto="$(find android/build -path '*src/main/AndroidManifest.xml' | head -1)"
[ -n "$manifesto" ] || manifesto=android/build/AndroidManifest.xml
python3 - "$manifesto" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf8').read()
extras = '''    <!-- televisão: sem tela de toque, com o controle -->
    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />
    <uses-feature android:name="android.software.leanback" android:required="false" />
    <uses-feature android:name="android.hardware.gamepad" android:required="false" />

'''
i = s.index('    <application')
s = s[:i] + extras + s[i:]
s = s.replace('<application', '<application\n        android:banner="@drawable/tv_banner"', 1)
open(p, 'w', encoding='utf8').write(s)
PY
atividade="$(find android/build -name GodotApp.java | head -1)"
python3 - "$atividade" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf8').read()
aqui = 'super.onCreate(savedInstanceState);\n'
assert s.count(aqui) == 1, 'GodotApp.java mudou: confira o pedido de 60 Hz'
s = s.replace(aqui, aqui + '''
		// sixty pictures a second, evenly, also on screens of 90 or 120
		android.view.WindowManager.LayoutParams tela = getWindow().getAttributes();
		tela.preferredRefreshRate = 60f;
		getWindow().setAttributes(tela);
''')
open(p, 'w', encoding='utf8').write(s)
PY
echo "Android TV pronto em android/build (manifesto: $manifesto, atividade: $atividade)"
