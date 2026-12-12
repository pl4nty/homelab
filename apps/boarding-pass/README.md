# boarding-pass

Scan an airline boarding pass barcode with the camera, see what it holds, and edit it into a new barcode.

Everything runs in the browser. [zxing-wasm](https://github.com/Sec-ant/zxing-wasm) reads PDF417, Aztec, QR and Data Matrix codes in a worker, and `src/bcbp.js` parses the IATA Bar Coded Boarding Pass (BCBP, Resolution 792) text. Nothing is uploaded: the CSP only allows `'self'`.

1. Tap **Scan with camera** and hold the barcode in view. Scanning continues, so you can read several passes in a row.
2. Or tap **Open photo**. Photos are also scanned in overlapping tiles, so a small barcode in a large photo is still found.
3. Open **All fields** to see each raw field next to its meaning. Hover a row to find it in the raw text.
4. Tap **Edit** to change fields and pick a barcode format. Field sizes are recomputed and the new barcode can be downloaded as a PNG.

Limits:

- Flight dates have no year in BCBP. The year comes from the date of issue when the pass has one, else the nearest date to today.
- The editor changes existing fields only. It can't add the conditional section to a pass that has none.
- Editing a signed pass leaves the airline's security data unchanged, so it no longer matches.
- Size fields that don't match the data are normalised on edit. Emirates paper passes, for example, count the security section in the variable field size.
