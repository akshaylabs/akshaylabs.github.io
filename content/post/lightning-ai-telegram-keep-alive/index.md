---
title: "Keeping Lightning AI Awake with a Telegram Ping-Pong Bot"
date: 2025-08-05T09:00:00+05:30
description: "Step-by-step tutorial on building a ping-pong keep-alive monitor with Python, Gradio, and Telegram for Lightning AI studios."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Python & Bots"]
series: ["Telegram & FastAPI Bots"]
stage: "evergreen"
tags: ["python", "telegram-bot", "gradio", "automation", "lightning-ai", "devops", "keep-alive"]
alt: "Lightning AI Keep-Alive Bot banner"
toc: true
aliases: ["/keep-alive/"]
---

This story begins with a familiar frustration for anyone who runs long tasks in cloud development environments. I was deep into a project scraping the Classplus API, a job that needed to run for hours in the background. My platform of choice was **[Lightning AI Studio](https://lightning.ai/)**, which is fantastic, but has one major feature designed to save resources: it automatically shuts down inactive instances.

## The Frustration

I'd leave my scraper running, only to return later to find the studio had shut down, killing my progress. I needed a way to signal to the platform, "Hey, I'm still here! Don't turn off the lights!"

## The Idea

The shutdown is triggered by inactivity—no key presses, no mouse movements, and critically, no network traffic. I realized that if I could generate consistent, small-scale network activity from within the studio, I could keep the system active.

My solution was a fully automated "ping-pong" bot system operated via Telegram.

## Architecture Overview

I decided to build a system with three core components, all running inside my Lightning AI instance:

1.  **The Ping Bot:** A script that sends a "ping" message to a public Telegram channel every few minutes. This generates outgoing network traffic.
2.  **The Pong Bot:** A second script that listens to the same channel. When it sees a "ping," it immediately replies with "pong," generating incoming network traffic.
3.  **The Control Panel:** A simple web UI built with [Gradio](https://www.gradio.app/) to monitor the bots, check their status, and manually trigger a ping if needed.

This constant, tiny chatter between the bots would be enough to keep the studio from falling asleep. And it worked perfectly.

---

## Peek Under the Hood: Explore the Code

I've packaged the entire project so you can inspect the files or run them locally:

- **Main Application (`main.py`):** Launches the bots and the Gradio web interface — [Download `main.py`](/downloads/lightning-ai-telegram-keep-alive/main.py)
- **Ping Scheduler (`ping_scheduler.py`):** Sends `ping` messages and runs the watchdog — [Download `ping_scheduler.py`](/downloads/lightning-ai-telegram-keep-alive/ping_scheduler.py)
- **Pong Responder (`pong_bot.py`):** Listens for pings and replies with `pong` — [Download `pong_bot.py`](/downloads/lightning-ai-telegram-keep-alive/pong_bot.py)
- **Project Dependencies (`requirements.txt`):** All required Python packages — [Download `requirements.txt`](/downloads/lightning-ai-telegram-keep-alive/requirements.txt)

---

## Technical Deep Dive: How the Code Works

Here is a breakdown of the key logic in each module.

### 1. `pong_bot.py` (The Listener)
This is the simplest component. Its only job is to listen and respond.
*   **Technology:** It uses the `py-telegram-bot-api` library to connect to Telegram's API.
*   **Core Logic:** The `@bot.channel_post_handler` is a decorator that tells the bot to execute a function only when a new message appears in the channel. The `func` filter ensures it only triggers if the message text is exactly "ping".
*   **Action:** When triggered, it sends "pong" back to the same channel and logs the timestamp.

### 2. `ping_scheduler.py` (The Initiator & Watchdog)
This is the heart of the keep-alive mechanism.
*   **Scheduling:** The `start_ping_loop` function runs an infinite `while` loop. Inside, it calls `send_ping()` and then `time.sleep(300)` to pause for 5 minutes before repeating.
*   **Sending Pings:** The `send_ping()` function makes a direct HTTP GET request to the Telegram Bot API endpoint (`/sendMessage`) to post "ping" in the channel.
*   **The Watchdog:** After a ping is sent, a `threading.Timer` starts a 12-second countdown. The `check_pong_watchdog` function then compares the timestamp of the last ping with the last pong. If the last pong is older than the last ping, it means a pong was missed, and it's logged.

### 3. `main.py` (The Conductor & UI)
This script brings everything together and provides a user interface.
*   **Multithreading:** To run the ping loop, the pong bot, and the web UI simultaneously, we use Python's `threading` module. Each major component is started in its own `daemon` thread.
*   **Gradio UI:** It uses `gradio` to create a simple web dashboard with buttons to refresh logs or send a ping.
*   **External Keep-Alive Hooks:** The Gradio app provides two powerful ways to be triggered externally:
    1.  **GET Request:** By visiting `YOUR_GRADIO_URL/?ping=true`.
    2.  **POST Request (API):** By calling the function's direct API endpoint. We'll explore this in the next section.

## Deployment Guide

1.  **Get Telegram Bots:** Talk to [@BotFather](https://t.me/botfather) on Telegram to create two bots and get their API tokens.
2.  **Create a Public Channel:** Create a new public Telegram channel (e.g., `@my_keepalive_pings`) and add both bots as administrators.
3.  **Configure the Environment:**
    *   Set `PING_BOT_TOKEN`, `PONG_BOT_TOKEN`, and `CHAT_ID` as environment variables (both scripts also accept fallback defaults in `ping_scheduler.py` and `pong_bot.py`).
4.  **Set Up in Lightning AI:**
    *   Upload the four project files to your studio instance.
    *   Open a terminal and install the dependencies:
        ```bash
        pip install -r requirements.txt
        ```
    *   Run the main application:
        ```bash
        python main.py
        ```
5.  **Monitor:** The terminal will output a public Gradio URL. Open it in your browser to view the control panel.

---

## Bonus: External Cron Heartbeat with `cron-job.org`

While a simple loop is good, a more resilient method is to call our Gradio function's API endpoint directly using **[cron-job.org](https://cron-job.org/)** via a POST request:

1.  **Get Your API URL:** `YOUR_GRADIO_URL/gradio_api/call/manual_ping`.
2.  **Configure the Cron Job:**
    *   **URL:** Your Gradio API URL (e.g., `https://....litng.ai/gradio_api/call/manual_ping`)
    *   **Request Method:** `POST`
    *   **Headers:** `Content-Type: application/json`
    *   **Request Body:**
        ```json
        {
          "data": []
        }
        ```
3.  **Set the Schedule:** Run every 5–10 minutes and save.

## Conclusion

Combining two lightweight Telegram bots with a Gradio dashboard reliably prevents idle studio shutdowns and keeps long-running jobs alive without manual intervention.

---

## Download Source Files

All four standalone scripts (with environment-variable token configuration) are hosted individually:

| File | Role | Link |
|---|---|---|
| `main.py` | Gradio dashboard & coordinator entrypoint | [Download](/downloads/lightning-ai-telegram-keep-alive/main.py) |
| `ping_scheduler.py` | Periodic ping loop & watchdog | [Download](/downloads/lightning-ai-telegram-keep-alive/ping_scheduler.py) |
| `pong_bot.py` | Telegram ping responder | [Download](/downloads/lightning-ai-telegram-keep-alive/pong_bot.py) |
| `requirements.txt` | Python dependencies (`pyTelegramBotAPI`, `gradio`, `schedule`) | [Download](/downloads/lightning-ai-telegram-keep-alive/requirements.txt) |

---

## References

*   **Cloud IDE:** [**Lightning AI**](https://lightning.ai/)
*   **UI Framework:** [**Gradio**](https://www.gradio.app/)
*   **Bot Creation:** [**Telegram's BotFather**](https://t.me/botfather)
*   **External Cron Service:** [**cron-job.org**](https://cron-job.org/)
