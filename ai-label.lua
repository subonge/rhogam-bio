-- AI 작성 글 표시
-- 글 frontmatter에 `ai: generated` 가 있으면 본문 맨 아래에 안내 박스를 넣는다.
-- (글 목록 카드의 "AI" 뱃지는 site-extras.html 이 posts-data.json 의 ai 값을 보고 붙임)
--
-- 문구를 바꾸고 싶으면 아래 TEXT 만 고치면 모든 글에 한꺼번에 반영됨.

local TEXT = {
  ko = "이 글은 AI가 작성하고 제가 검토했습니다.",
  en = "This post was written by AI and reviewed by me.",
}

function Pandoc(doc)
  local ai = doc.meta.ai and pandoc.utils.stringify(doc.meta.ai) or ""
  if ai ~= "generated" then return nil end

  -- Quarto가 lang 기본값을 "en"으로 채우므로 lang 대신 파일 위치(posts/en/)로 판단
  local input = (quarto and quarto.doc and quarto.doc.input_file)
    or (PANDOC_STATE.input_files and PANDOC_STATE.input_files[1]) or ""
  local is_en = input:find("/posts/en/", 1, true) ~= nil or input:find("^posts/en/") ~= nil
  local text = is_en and TEXT.en or TEXT.ko

  local notice = pandoc.RawBlock("html",
    '<div class="ai-notice"><span class="ai-badge">AI</span><span>' .. text .. '</span></div>')
  doc.blocks:insert(notice)
  return doc
end
