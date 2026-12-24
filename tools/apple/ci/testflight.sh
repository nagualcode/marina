#!/bin/bash
# Assina com a conta de quem publica e envia ao TestFlight. A Apple cria e guarda os certificados (assinatura na nuvem):
# basta a chave da App Store Connect, que vem dos segredos do repositório e é apagada no fim.
set -euo pipefail
pasta="$1"
for v in APPLE_TEAM_ID ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_BASE64; do
  [ -n "${!v:-}" ] || { echo "::error::falta o segredo $v (tools/apple/LEIA-ME.md explica como criar)"; exit 1; }
done
chave="$RUNNER_TEMP/AuthKey_$ASC_KEY_ID.p8"
trap 'rm -f "$chave"' EXIT
echo "$ASC_KEY_BASE64" | base64 -d > "$chave"
cd "$pasta"
sed -i '' "s/DEVELOPMENT_TEAM = [A-Z0-9X]*;/DEVELOPMENT_TEAM = $APPLE_TEAM_ID;/" Marina.xcodeproj/project.pbxproj
quem=(-allowProvisioningUpdates -authenticationKeyPath "$chave" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")
xcodebuild -project Marina.xcodeproj -scheme Marina -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -archivePath /tmp/Marina.xcarchive CURRENT_PROJECT_VERSION="$NUMERO" "${quem[@]}" archive | tail -5
cat > /tmp/opcoes.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>upload</string>
<key>teamID</key><string>$APPLE_TEAM_ID</string>
<key>signingStyle</key><string>automatic</string>
<key>uploadSymbols</key><true/>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath /tmp/Marina.xcarchive -exportOptionsPlist /tmp/opcoes.plist -exportPath /tmp/saida "${quem[@]}" | tail -10
echo "Enviado. Em alguns minutos a compilação $NUMERO aparece na App Store Connect, na aba TestFlight."
