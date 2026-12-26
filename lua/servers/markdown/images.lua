---@type table<string, string>
local IMAGES_QUERY_BY_LANGUAGE = {
  markdown = '',
  markdown_inline = [[
((image
  [
    (link_destination) @image.src
    (image_description (shortcut_link ((link_text) @image.src)))
  ]
  (#gsub! @image.src "|.*" "")
  (#gsub! @image.src "^<" "")
  (#gsub! @image.src ">$" "")
) @image
  (#not-scaled-markdown-inlaid? @image))
]],
  html = [[
((element
  (start_tag
    (tag_name) @tag (#eq? @tag "img")
    (attribute
      (attribute_name) @attr_name (#eq? @attr_name "src")
      (quoted_attribute_value (attribute_value) @image.src)
    )
  )
) @image
  (#not-scaled-markdown-inlaid? @image))

((self_closing_tag
  (tag_name) @tag (#eq? @tag "img")
  (attribute
    (attribute_name) @attr_name (#eq? @attr_name "src")
    (quoted_attribute_value (attribute_value) @image.src)
  )
) @image
  (#not-scaled-markdown-inlaid? @image))

(element
  (start_tag (tag_name) @tag (#eq? @tag "svg"))
  (#set! image.ext "svg")
) @image @image.content
]],
}

---@class markdown_images
local markdown_images = {}

function markdown_images.skip_inlaid()
  for language, query_text in pairs(IMAGES_QUERY_BY_LANGUAGE) do
    vim.treesitter.query.set(language, 'images', query_text)
  end
end

return markdown_images
