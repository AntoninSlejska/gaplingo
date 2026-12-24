# iOS Share Sheet Shortcut ("Send to GapLingo")

iOS Safari does not support the Web Share Target API for installed PWAs. An Apple Shortcut adds **Send to GapLingo** directly to the iPhone and iPad Share Sheet without an App Store developer account or bookmarklet scripts.

## Option A: 2-action URL Shortcut (recommended with CORS proxy)

Use this option when `CORS_PROXY_URL` is configured for GapLingo Web.

1. Open the **Shortcuts** app on iPhone, iPad, or Mac and create a new Shortcut named **Send to GapLingo**.
2. Tap the Shortcut details icon and turn on **Show in Share Sheet**. Restrict accepted types to **Safari web pages** and **URLs**.
3. Add action **URL Encode**: set the input to **Shortcut Input** and mode to **Encode**.
4. Add action **Open URLs**: set the URL to:
   ```text
   https://www.slejska.eu/gaplingo/#/import-text?autoFetch=1&url=[URL Encoded Text]
   ```
   Replace `[URL Encoded Text]` with the variable produced by step 3.

When you tap **Share -> Send to GapLingo** in Safari, GapLingo opens and fetches the article automatically.

## Option B: 4-action serverless Safari Reader Shortcut

Use this option if you deploy GapLingo Web without a CORS proxy.

1. Create a Shortcut named **Send to GapLingo** with **Show in Share Sheet** enabled for **Safari web pages** and **URLs**.
2. Add **Get Article using Safari Reader** using **Shortcut Input**.
3. Add **URL Encode** actions for the article **Body**, **Title**, and **URL**.
4. Add **Open URLs** with:
   ```text
   https://www.slejska.eu/gaplingo/#/import-text?title=[Encoded Title]&url=[Encoded URL]&text=[Encoded Body]
   ```

## Publishing the one-tap install link

1. Long-press the finished Shortcut (or right-click on Mac) and select **Share -> Copy iCloud Link**.
2. Open the GitHub repository **Settings -> Secrets and variables -> Actions -> Variables**.
3. Add a variable named `IOS_SHORTCUT_URL` with the `https://www.icloud.com/shortcuts/...` URL.

When `IOS_SHORTCUT_URL` is set, the `build-web` job in `.github/workflows/release.yml` passes it to GapLingo Web and the **iPhone Shortcut** sheet shows a direct **Install Apple Shortcut** button.
