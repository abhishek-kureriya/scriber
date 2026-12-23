# Installing Scriber (step by step)

Scriber is a Mac menu bar app. There is no download button yet, so you build it once on your own Mac. It takes about 30–60 minutes the first time, mostly waiting for Xcode to download. You don't need to know how to code. Just copy and paste the commands.

## What you need

- A Mac with **macOS 14 (Sonoma) or newer**. Apple Silicon (M1/M2/M3/M4) and Intel Macs both work.
- About **20 GB of free disk space** (Xcode is large).
- An **internet connection** and an **Apple ID** (free) to download Xcode.
- Access to this repository on GitHub.

To check your macOS version, click the Apple menu → **About This Mac**.

---

## Step 1: Install Xcode

Xcode is Apple's free developer tool. Scriber needs it to be built.

1. Open the **App Store** on your Mac.
2. Search for **Xcode** and click **Get**, then **Install**. It's a big download, so this can take a while.
3. When it finishes, open **Xcode** once. Click **Agree** on the license and let it install any extra components it asks for.
4. Quit Xcode.

## Step 2: Open Terminal

Terminal is a built-in app where you paste commands.

1. Press **Cmd + Space**, type **Terminal**, and press **Enter**.
2. Leave it open for the next steps.

## Step 3: Point your Mac at Xcode

Paste this and press Enter. It asks for your Mac password. You won't see the characters as you type, which is normal.

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

Then accept the license:

```bash
sudo xcodebuild -license accept
```

## Step 4: Install Homebrew and XcodeGen

Homebrew is a tool that installs other tools. XcodeGen builds the Xcode project for Scriber.

**If you already have Homebrew** (typing `brew --version` shows a version number), skip the first command.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Follow what it prints on screen. On Apple Silicon Macs it ends with a "Next steps" section containing two commands. **Copy and run those two commands too**, or the next step won't work.

Now install XcodeGen:

```bash
brew install xcodegen
```

## Step 5: Download Scriber

```bash
cd ~/Documents
git clone https://dnb.ghe.com/Abhishek-Kureriya/scriber.git
cd scriber
```

If Terminal asks you to install "command line developer tools", click **Install** and run the commands again afterwards.

If it asks for a username and password, use your GitHub login. If it says you don't have access, ask Abhishek to give you access to the repository.

## Step 6: Build Scriber

Run these two commands one after the other. The second takes a few minutes. When it finishes, you should see **BUILD SUCCEEDED**.

```bash
xcodegen generate
```

```bash
xcodebuild -project Scriber.xcodeproj -scheme Scriber -configuration Release -derivedDataPath build CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual build
```

## Step 7: Move Scriber to Applications

```bash
cp -R build/Build/Products/Release/Scriber.app /Applications/
open /Applications/Scriber.app
```

A **microphone icon** appears in the menu bar at the top of your screen. Scriber has no Dock icon. This is normal.

If macOS says the app "can't be opened because it is from an unidentified developer", open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to Scriber.

---

## First-time setup

### Give Scriber permission

When prompted, click **Allow** for:

- **Microphone**, to hear your voice.
- **Speech Recognition**, to turn your voice into text.

Scriber also needs **Accessibility** to type into other apps:

1. Open **System Settings → Privacy & Security → Accessibility**.
2. Click **+**, choose **Scriber** from the Applications folder, and switch it **on**.

You can see the status of all three permissions in Scriber's settings.

### Set up the AI (optional)

Right-click the mic icon → **Settings**, then enter:

- **API base URL** and **API key** for an OpenAI-compatible service
- **Model** name
- Turn on **Auto-correct grammar with AI**

Ask Abhishek for these values if you don't have them. Without them, Scriber still works. It types your words exactly as it heard them, with no AI polishing.

---

## Using Scriber

1. Click where you want to type (Slack, Notes, email, and so on).
2. Click the **mic icon** in the menu bar.
3. Pick your language and click **Record**. Speak naturally.
4. Click **Stop & Type**. Scriber pastes the finished message where your cursor was.

Short voice notes of about **1 minute or less** work best.

---

## Updating Scriber later

Quit Scriber (right-click the mic icon → **Quit**), then run:

```bash
cd ~/Documents/scriber
git pull
xcodegen generate
xcodebuild -project Scriber.xcodeproj -scheme Scriber -configuration Release -derivedDataPath build CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual build
cp -R build/Build/Products/Release/Scriber.app /Applications/
open /Applications/Scriber.app
```

After an update, macOS may ask you to grant **Accessibility** again. Remove Scriber from the list with **−**, add it again, and switch it on.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `xcodegen: command not found` | Redo Step 4, including the "Next steps" commands Homebrew printed. Then close and reopen Terminal. |
| `xcode-select: error` or "requires Xcode" | Open Xcode once, then redo Step 3. |
| Build fails with a "macOS version" error | Your Mac is older than macOS 14. Scriber needs Sonoma or newer. |
| The mic icon doesn't appear | Quit and reopen Scriber. The menu bar can hide icons if it's full, so try closing other menu bar apps. |
| Text isn't typed into my app | Check that Scriber is switched **on** under Accessibility (see "Give Scriber permission"). |
| Nothing is transcribed | Check the Microphone and Speech Recognition permissions. Also check that the language you picked matches what you spoke. |
| Debug log | Scriber writes a log to `/tmp/scriber.log`. Send it to Abhishek if something is wrong. |
