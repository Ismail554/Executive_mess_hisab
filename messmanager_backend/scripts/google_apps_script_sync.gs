/**
 * Executive Mess Hisab — Google Apps Script Sync Companion
 *
 * Supports TWO zero-cost workflows:
 *  1) Push Webhook (`doPost`): Receives real-time `append` / `upsert` payloads from Firebase Cloud Functions.
 *  2) Scheduled Pull (`syncFromFirestoreRest`): Runs every 1-5 minutes inside Google Sheets (Spark plan compatible)
 *     to pull new `auditEvents`, `journals`, and `sharedBazarViews` from Firestore REST API.
 *
 * Script Properties (File -> Project settings -> Script properties):
 *  - SPREADSHEET_ID: Optional default spreadsheet ID (uses active spreadsheet if omitted)
 *  - WEBHOOK_SECRET: Optional shared secret checked on `doPost(e)`
 *  - FIREBASE_PROJECT_ID: Required only for `syncFromFirestoreRest`
 *  - MESS_ID: Required only for `syncFromFirestoreRest` (e.g. executive_mess_1)
 *  - FIRESTORE_ID_TOKEN: Optional Firebase Auth ID token / OAuth token if Firestore rules require auth
 */

function doPost(e) {
  try {
    var payload = JSON.parse(e.postData.contents);
    var props = PropertiesService.getScriptProperties();
    var expectedSecret = props.getProperty('WEBHOOK_SECRET');
    if (expectedSecret && payload.secret !== expectedSecret) {
      return jsonResponse({ ok: false, error: 'Unauthorized webhook secret' });
    }

    var ssId = payload.spreadsheetId || props.getProperty('SPREADSHEET_ID');
    var ss = ssId ? SpreadsheetApp.openById(ssId) : SpreadsheetApp.getActiveSpreadsheet();
    var sheet = getOrCreateSheet_(ss, payload.sheetName, payload.headers || []);

    if (payload.action === 'upsert' && payload.keyValue) {
      upsertRow_(sheet, String(payload.keyValue), (payload.rows && payload.rows[0]) || []);
    } else if (payload.action === 'replace' && payload.rows && payload.rows.length > 0) {
      sheet.clearContents();
      var maxCols = 1;
      for (var c = 0; c < payload.rows.length; c++) {
        if (payload.rows[c].length > maxCols) maxCols = payload.rows[c].length;
      }
      var normalized = payload.rows.map(function (r) {
        var copy = r.slice();
        while (copy.length < maxCols) copy.push('');
        return copy;
      });
      sheet.getRange(1, 1, normalized.length, maxCols).setValues(normalized);
    } else if (payload.rows && payload.rows.length > 0) {
      appendRows_(sheet, payload.rows);
    }

    return jsonResponse({ ok: true, action: payload.action || 'append', sheetName: payload.sheetName });
  } catch (err) {
    return jsonResponse({ ok: false, error: err && err.message ? err.message : String(err) });
  }
}

function getOrCreateSheet_(ss, sheetName, headers) {
  var sheet = ss.getSheetByName(sheetName);
  if (!sheet) {
    sheet = ss.insertSheet(sheetName);
    if (headers && headers.length > 0) {
      sheet.getRange(1, 1, 1, headers.length).setValues([headers]);
      sheet.setFrozenRows(1);
    }
  }
  return sheet;
}

function appendRows_(sheet, rows) {
  if (!rows || rows.length === 0) return;
  var lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    var startRow = sheet.getLastRow() + 1;
    sheet.getRange(startRow, 1, rows.length, rows[0].length).setValues(rows);
  } finally {
    lock.releaseLock();
  }
}

function upsertRow_(sheet, keyValue, row) {
  if (!row || row.length === 0) return;
  var lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    var lastRow = sheet.getLastRow();
    var matchRow = -1;
    if (lastRow >= 2) {
      var keys = sheet.getRange(2, 1, lastRow - 1, 1).getValues();
      for (var i = 0; i < keys.length; i++) {
        if (String(keys[i][0]) === keyValue) {
          matchRow = i + 2;
          break;
        }
      }
    }
    var targetRow = matchRow !== -1 ? matchRow : lastRow + 1;
    sheet.getRange(targetRow, 1, 1, row.length).setValues([row]);
  } finally {
    lock.releaseLock();
  }
}

function syncFromFirestoreRest() {
  var props = PropertiesService.getScriptProperties();
  var projectId = props.getProperty('FIREBASE_PROJECT_ID');
  var messId = props.getProperty('MESS_ID') || 'executive_mess_1';
  if (!projectId) {
    throw new Error('Set FIREBASE_PROJECT_ID in Script Properties before running syncFromFirestoreRest.');
  }

  var ssId = props.getProperty('SPREADSHEET_ID');
  var ss = ssId ? SpreadsheetApp.openById(ssId) : SpreadsheetApp.getActiveSpreadsheet();
  var idToken = props.getProperty('FIRESTORE_ID_TOKEN');
  var headers = idToken ? { Authorization: 'Bearer ' + idToken } : {};

  pullCollection_(ss, projectId, messId, 'auditEvents', 'Audit_Logs', headers, function (docId, fields) {
    return [
      docId,
      readStr_(fields.createdAtUtc),
      messId,
      readStr_(fields.action),
      readStr_(fields.actorUid),
      readStr_(fields.entity),
      readStr_(fields.journalId),
      readStr_(fields.reason),
    ];
  });
}

function pullCollection_(ss, projectId, messId, collectionName, sheetName, headers, mapper) {
  var url =
    'https://firestore.googleapis.com/v1/projects/' +
    encodeURIComponent(projectId) +
    '/databases/(default)/documents/messes/' +
    encodeURIComponent(messId) +
    '/' +
    collectionName +
    '?pageSize=100';
  var res = UrlFetchApp.fetch(url, { headers: headers, muteHttpExceptions: true });
  if (res.getResponseCode() !== 200) {
    throw new Error('Firestore REST fetch failed (' + res.getResponseCode() + '): ' + res.getContentText());
  }
  var json = JSON.parse(res.getContentText());
  var docs = json.documents || [];
  var sheet = getOrCreateSheet_(ss, sheetName, []);
  var existingKeys = {};
  var lastRow = sheet.getLastRow();
  if (lastRow >= 2) {
    var col = sheet.getRange(2, 1, lastRow - 1, 1).getValues();
    for (var i = 0; i < col.length; i++) {
      existingKeys[String(col[i][0])] = true;
    }
  }

  var newRows = [];
  for (var j = 0; j < docs.length; j++) {
    var parts = String(docs[j].name).split('/');
    var docId = parts[parts.length - 1];
    if (!existingKeys[docId]) {
      newRows.push(mapper(docId, docs[j].fields || {}));
    }
  }
  if (newRows.length > 0) {
    appendRows_(sheet, newRows);
  }
}

function readStr_(fieldObj) {
  return fieldObj && fieldObj.stringValue ? fieldObj.stringValue : '';
}

function jsonResponse(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}
