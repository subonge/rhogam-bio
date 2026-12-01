-- 사진 갤러리(.photo-row) 처리
--
-- 1) 자동 묶기: 빈 줄 없이 연달아 붙여 쓴 이미지 줄(2장 이상)은
--    ::: {.photo-row} 로 감싼 것과 똑같이 가로 갤러리가 된다.
--
--      ![](a.jpg)
--      ![](b.jpg)
--      ![](c.jpg)
--
--    (사진 사이에 빈 줄을 넣으면 예전처럼 한 장씩 따로 나옴)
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
local strip_obsidian_size = {
  Image = function(img)
    local alt = pandoc.utils.stringify(img.caption)
    if alt:match("^%d+$") or alt:match("^%d+x%d+$") then
      img.caption = {}
      return img
    end
  end,
}

-- 1단계: 여러 장이 붙은 문단 → 한 장씩 문단으로 나눠 .photo-row Div 로 감싸기
local group_lines = {
  Para = function(el)
    local imgs = only_images(el)
    if imgs and #imgs >= 2 then
      local paras = {}
      for _, img in ipairs(imgs) do
        table.insert(paras, pandoc.Para({ img }))
      end
      return pandoc.Div(paras, pandoc.Attr("", { "photo-row" }))
    end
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
