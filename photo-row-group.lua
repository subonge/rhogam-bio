-- 사진 갤러리(.photo-row) 처리
--
-- 1) 자동 묶기: 글 사이에 끼지 않고 연달아 나오는 사진(2장 이상)은
--    ::: {.photo-row} 로 감싼 것과 똑같이 가로 갤러리가 된다.
--    사진 사이 빈 줄 유무, 한 줄에 붙여 쓰기 모두 상관없음
--    (Obsidian 드래그 앤 드롭이 넣는 빈 줄 그대로 둬도 됨).
--
--      ![](a.jpg)
--
--      ![](b.jpg)
--      ![](c.jpg)
--
--    사진 한 장만 단독으로 있으면 예전처럼 크게 한 장.
--    기존 ::: {.photo-row} ... ::: 방식도 그대로 동작한다.
--
-- 2) 같은 갤러리 안의 이미지에 공유 group 을 자동 부여
--    → 라이트박스에서 클릭 확대 후 좌우로 넘기기(같은 갤러리)가 group 없이도 동작

-- 문단이 이미지(와 줄바꿈/공백)만으로 이루어져 있으면 이미지 목록을, 아니면 nil
local function only_images(para)
  local imgs = {}
  for _, inl in ipairs(para.content) do
    if inl.t == "Image" then
      table.insert(imgs, inl)
    elseif inl.t ~= "SoftBreak" and inl.t ~= "Space" and inl.t ~= "LineBreak" then
      return nil
    end
  end
  return imgs
end

local function is_photo_row(el)
  return el.t == "Div" and el.classes:includes("photo-row")
end

-- 0단계: Obsidian 크기 지정 문법(![120](...) / ![120x80](...))의 숫자는
-- 사이트에서 대체텍스트·라이트박스 제목으로 새어 나오지 않게 지움
local function is_size(alt)
  return alt:match("^%d+$") or alt:match("^%d+x%d+$")
end

local strip_obsidian_size = {
  -- ![120](x) 가 한 줄에 단독으로 있으면 캡션 "120" 짜리 그림이 되므로 그냥 사진 문단으로
  Figure = function(fig)
    if is_size(pandoc.utils.stringify(fig.caption.long)) then
      local img
      pandoc.walk_block(fig, { Image = function(i) img = img or i end })
      if img then
        img.caption = {}
        return pandoc.Para({ img })
      end
    end
  end,
  Image = function(img)
    local alt = pandoc.utils.stringify(img.caption)
    if is_size(alt) then
      img.caption = {}
      return img
    end
  end,
}

-- 1단계: 사진만 있는 문단이 2장 이상 이어지면(사이 빈 줄 있어도 됨)
-- 한 장씩 문단으로 나눠 .photo-row Div 로 감싸기
local function flush(out, run)
  local n = 0
  for _, r in ipairs(run) do n = n + #r.imgs end
  if n >= 2 then
    local paras = {}
    for _, r in ipairs(run) do
      for _, img in ipairs(r.imgs) do table.insert(paras, pandoc.Para({ img })) end
    end
    out:insert(pandoc.Div(paras, pandoc.Attr("", { "photo-row" })))
  else
    for _, r in ipairs(run) do out:insert(r.block) end -- 1장(또는 0장)이면 원래대로
  end
end

local group_lines = {
  Blocks = function(blocks)
    local out = pandoc.Blocks({})
    local run = {}
    for _, b in ipairs(blocks) do
      local imgs = (b.t == "Para") and only_images(b) or nil
      if imgs and #imgs > 0 then
        table.insert(run, { imgs = imgs, block = b })
      else
        flush(out, run); run = {}
        out:insert(b)
      end
    end
    flush(out, run)
    return out
  end,
}

-- 2단계: .photo-row 정리(안쪽에 생긴 중첩 photo-row 펼치기) + group 부여
local counter = 0
local assign_groups = {
  traverse = "topdown",
  Div = function(el)
    if not is_photo_row(el) then return nil end

    local flat = {}
    for _, b in ipairs(el.content) do
      if is_photo_row(b) then
        for _, inner in ipairs(b.content) do table.insert(flat, inner) end
      else
        table.insert(flat, b)
      end
    end
    el.content = flat

    counter = counter + 1
    local gid = "photorow-" .. counter
    el = pandoc.walk_block(el, {
      Image = function(img)
        if not img.attributes["group"] then
          img.attributes["group"] = gid
        end
        return img
      end
    })
    return el, false
  end,
}

return { strip_obsidian_size, group_lines, assign_groups }
