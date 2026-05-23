const {setGlobalOptions} = require("firebase-functions/v2");
const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");
const {google} = require("googleapis");

setGlobalOptions({maxInstances: 10});

// 🔐 Google Auth
const auth = new google.auth.GoogleAuth({
  keyFile: "service-account.json",
  scopes: ["https://www.googleapis.com/auth/spreadsheets"],
});

// 🔥 Firestore → Google Sheet
exports.addUserToSheet = onDocumentCreated("users/{userId}", async (event) => {
  try {
    const user = event.data.data();

    const client = await auth.getClient();
    const sheets = google.sheets({version: "v4", auth: client});

    await sheets.spreadsheets.values.append({
      spreadsheetId: "1MrpVjELaeea0ZlSwgsvXu6FGD7JgrsCl5O0RxCwGsyc",
      range: "Sheet1!A:D",
      valueInputOption: "RAW",
      resource: {
        values: [
          [
            user.name || "",
            user.email || "",
            user.phone || "",
            new Date().toLocaleString(),
          ],
        ],
      },
    });

    logger.info("✅ Data added to Google Sheet");
  } catch (error) {
    logger.error("❌ Error:", error);
  }
});
