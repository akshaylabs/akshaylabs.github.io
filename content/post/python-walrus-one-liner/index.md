---
title: "Best of Python: Walrus Operator One-Liner"
date: 2025-02-22T00:00:00+05:30
description: "Breaking down a compact Python one-liner using list comprehensions, walrus assignment, and string formatting."
author: "Akshay Pratap Singh"
type: "post"
draft: false
categories: ["Notes & Reflections"]
stage: "seedling"
tags: ["python", "snippets"]
alt: "Python illustration"
aliases: ["/best-of-python/"]
---

A single Python expression that prompts for two numbers, stores them, formats the equation, and prints the total — all without intermediate statements.

## The Snippet

```python
print(
    "The sum of",
    " and ".join(
        map(
            str,
            nums := [
                int(input(f"Enter your {i} number: "))
                for i in ["first", "second"]
            ],
        )
    ),
    "is:",
    sum(nums),
)
```

![Python one-liner illustration](python_img.webp)

## Key Concepts Used

- **List Comprehensions:** Collects and parses both user inputs in a single pass.
- **Walrus Operator (`:=`):** Binds the generated list to `nums` inline so `sum(nums)` can reuse it immediately.
- **String Formatting & Mapping:** Converts each integer with `map(str, ...)` and joins them cleanly for display.
