// Google Apps Script that stores the comments of the web page in a Google Sheet.
// It is pasted into the sheet (Extensions > Apps Script); see the README.
// To hide a comment from the page, write anything in the "hide" column of its row.
const COLUMNS = ["date", "figure", "name", "text", "link", "hide"];

function getSheet() {
  const sheet = SpreadsheetApp.getActiveSpreadsheet().getSheets()[0];
  if (sheet.getLastRow() === 0) sheet.appendRow(COLUMNS);
  return sheet;
}

function reply(content) {
  return ContentService.createTextOutput(JSON.stringify(content)).setMimeType(ContentService.MimeType.JSON);
}

// The page asks for the comments
function doGet() {
  const rows = getSheet().getDataRange().getValues().slice(1);
  return reply(rows.filter(row => row[5] === "").map(row => ({
    date: row[0], figure: String(row[1]), name: String(row[2]), text: String(row[3]), link: String(row[4])
  })));
}

// The page sends a new comment
function doPost(event) {
  const lock = LockService.getScriptLock();
  try {
    const comment = JSON.parse(event.postData.contents);
    // The "website" field is invisible to people; only robots fill it in
    if (comment.website || !comment.name || !comment.text) return reply({ok: false});
    // Keep text as text: a cell starting with = + - or @ could run as a formula
    const clean = (value, size) => String(value || "").slice(0, size).replace(/^([=+\-@])/, "'$1");
    lock.waitLock(10000);
    getSheet().appendRow([new Date(), clean(comment.figure, 40), clean(comment.name, 80),
                          clean(comment.text, 3000), clean(comment.link, 1000), ""]);
    return reply({ok: true});
  } catch (error) {
    return reply({ok: false});
  } finally {
    lock.releaseLock();
  }
}
