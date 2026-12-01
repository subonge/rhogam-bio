---
title: 새 글 제목
date: 2026-04-23
categories:
  - Living in US
  - Life in Dallas
description: 한 줄 설명
draft: true
image: ../../../images/living-in-us/diary/파일명.png
# ↓ 사진 위주 일기 글이면 이 줄 유지 (사진 자동 스타일 + 가로 스크롤 갤러리). 일반 글이면 지워도 됨
body-classes: diary-post
---

<!--
=====================================================================
 사용법 (이 파일을 posts/diary/2026-08-weekN.md 로 복사해서 씀)
 1) 위 프론트매터에서 title / date / description / image 만 바꾸기
    - body-classes: diary-post 줄은 그대로 둘 것 (사진 자동 스타일)
    - draft: true → 다 쓰고 공개할 때 false 로
 2) 사진은 posts/images/diary/2026-08-weekN/ 폴더에 넣고,
    Obsidian 편집창으로 드래그하면 경로가 자동으로 들어감
 3) 아래 예시 구조를 참고해서 실제 일기를 쓰면 됨
=====================================================================
-->

이번 주를 한 줄로 요약하는 도입부.

---

## Day 1 — 8월 N일 (요일) · 소제목

그날 있었던 일을 편하게 쓴다. 사진 한 장은 그냥 이렇게 넣으면 됨 (클릭하면 확대):

![](../../../images/living-in-us/diary/2026-08-weekN/사진.jpg)

---

## Day 2 — 8월 N일 (요일) · 소제목

사진 여러 장을 한 줄에 나란히(좌우 스크롤·넘기기) 넣고 싶으면
**사진을 글 사이에 끼우지 않고 연달아** 넣으면 된다 (자동으로 갤러리가 됨, 사이 빈 줄 있어도 OK):

![](../../../images/living-in-us/diary/2026-08-weekN/사진1.jpg)
![](../../../images/living-in-us/diary/2026-08-weekN/사진2.jpg)
![](../../../images/living-in-us/diary/2026-08-weekN/사진3.jpg)

---

## 서식 참고 (작성 시 삭제)

### 제목

```
# 제목 1 (H1)
## 제목 2 (H2)
### 제목 3 (H3)
#### 제목 4 (H4)
```

### 텍스트 강조

```
**굵게**
*기울임*
~~취소선~~
`인라인 코드`
```

<mark>형광펜 하이라이트</mark> → `<mark>텍스트</mark>`

### 구분선

```
---
```
---
### 목록

```
- 항목 1
- 항목 2
  - 하위 항목

1. 순서 있는 항목
2. 두 번째
```
- 항목 1
- 항목 2
  - 하위 항목

1. 순서 있는 항목
2. 두 번째
### 표

```
| 열1 | 열2 | 열3 |
|-----|-----|-----|
| 내용 | 내용 | 내용 |
```

| 열1  | 열2  | 열3  |     |     |
| --- | --- | --- | --- | --- |
| 내용  | 내용  | 내용  |     |     |
### 인용

```
> 인용문 텍스트
```

> 이렇게 보입니다
### 링크 & 이미지

```
[링크 텍스트](URL)
![이미지 설명](../../../images/living-in-us/diary/파일명.png)
```

### 사진 — 일기 (body-classes: diary-post 필요)

사진 한 장 (클릭하면 확대됨). 경로는 Obsidian에 파일을 드래그하면 자동 입력됨:

```
![](../../../images/living-in-us/diary/2026-08-weekN/사진.jpg)
```

여러 장을 한 줄에 나란히(좌우 스크롤 + 넘기기). **사진을 연달아** 넣으면 자동으로 갤러리가 된다
(사이 빈 줄 유무 상관없음 — Obsidian 드래그 앤 드롭 그대로 OK. 사진 한 장만 단독이면 크게 한 장.
예전 `::: {.photo-row}` 방식도 그대로 동작):

```
![](../../../images/living-in-us/diary/2026-08-weekN/사진1.jpg)
![](../../../images/living-in-us/diary/2026-08-weekN/사진2.jpg)
```

### 콜아웃 (Quarto 전용)

```
::: {.callout-note}
참고 내용
:::

::: {.callout-tip}
팁 내용
:::

::: {.callout-warning}
주의 내용
:::

::: {.callout-important}
중요 내용
:::
```

::: {.callout-tip}
콜아웃은 이렇게 보입니다.
:::

### HTML 직접 입력

```html
<!-- 글자 색상 -->
<span style="color: #e74c3c;">빨간 텍스트</span>

<!-- 글자 크기 -->
<span style="font-size: 1.2em;">큰 텍스트</span>

<!-- 가운데 정렬 -->
<div style="text-align: center;">가운데 정렬 텍스트</div>

<!-- 형광펜 -->
<mark>하이라이트</mark>

<!-- 줄바꿈 강제 -->
텍스트<br>다음 줄

<!-- 각주 -->
본문 텍스트[^1]

[^1]: 각주 내용은 여기에
```
