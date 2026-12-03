---
title: "Telegram Webhook Bot on Hugging Face Spaces"
date: 2025-02-09T00:00:00+05:30
description: "Step-by-step guide to registering Telegram webhooks and deploying a containerized FastAPI bot handler on Hugging Face Spaces."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Python & Bots"]
series: ["Telegram & FastAPI Bots"]
stage: "budding"
tags: ["python", "telegram-bot", "webhook", "fastapi", "huggingface-spaces"]
alt: "Telegram Webhook Bot on Hugging Face Spaces"
toc: true
aliases: ["/Telegram-bot-on-hf-spaces/", "/telegram-bot-on-hf-spaces/"]
---

A step-by-step guide to wiring up a **Telegram Webhook URL** and containerizing a **FastAPI** bot for **Hugging Face Spaces** using Docker.

## Part 1: Registering the Telegram Webhook

### 1. Create a Bot Token
Create a bot using [@BotFather](https://t.me/BotFather) on Telegram and copy the API token (`123456789:ABCDEFGHIJKLMNOPQRSTUVWXYZ`).

### 2. Deploy an HTTPS Endpoint
Host a FastAPI or Flask app on a Space that exposes a public HTTPS `/webhook` endpoint.

### 3. Set the Webhook URL
Register the webhook with Telegram once via `curl`:

```bash
curl -X POST "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/setWebhook" \
     -H "Content-Type: application/json" \
     -d '{"url": "https://your-huggingface-space-url.com/webhook"}'
```

If you also use Hugging Face Space **Webhooks** in your Space settings, add your target Space and set the webhook URL format to `https://your-huggingface-space-url.com/webhook`.

Verify the registration in your browser:

```text
https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getWebhookInfo
```

---

## Part 2: Containerizing the FastAPI Bot

### Project Structure

```text
telegram-bot-docker/
├── app.py
├── requirements.txt
└── Dockerfile
```

### FastAPI Application (`app.py`)

```python
from fastapi import FastAPI, Request

app = FastAPI()


@app.post("/webhook")
async def telegram_webhook(request: Request):
    update = await request.json()

    if "message" in update:
        chat_id = update["message"]["chat"]["id"]
        return {
            "method": "sendMessage",
            "chat_id": chat_id,
            "text": "Hello! This message is sent via webhook.",
        }

    return {"status": "ok"}
```

### Dependencies (`requirements.txt`)

```text
fastapi
uvicorn[standard]
requests
```

### Dockerfile

Hugging Face Spaces routes traffic to port `7860`:

```dockerfile
FROM python:3.9-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --upgrade pip && pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 7860

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "7860"]
```

---

## Running Locally & Deploying

### Build & Run with Docker

```bash
docker build -t telegram-bot .
docker run -d -p 7860:7860 telegram-bot
```

### Deploy to Hugging Face Spaces

1. Create a new Space on Hugging Face and select **Docker** as the SDK.
2. Push `Dockerfile`, `app.py`, and `requirements.txt` to the Space repository.

### Key Takeaways

- Because Telegram pushes updates to `/webhook` and this handler returns the `sendMessage` payload directly in the HTTP response, no polling loop or outbound wrapper library is required.
- Ensure `app = FastAPI()` is exposed at module scope so `uvicorn app:app` can bind port `7860`.
