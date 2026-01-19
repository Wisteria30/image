#!/bin/bash
set -euo pipefail

# Configuration
REPO_NAME="${REPO_NAME:-image}"
BASE_URL="${BASE_URL:-https://wisteria30.github.io/${REPO_NAME}}"
STATIC_DIR="public/static"
DIST_DIR="dist"
SITE_TITLE="Image Preview"

# Clean and create dist directory
rm -rf "${DIST_DIR}"
mkdir -p "${DIST_DIR}/static"

# Copy static files
cp -r "${STATIC_DIR}/"* "${DIST_DIR}/static/" 2>/dev/null || true

# Remove .DS_Store files
find "${DIST_DIR}" -name ".DS_Store" -delete

# Generate HTML for each image
generate_image_page() {
    local image_path="$1"
    local filename=$(basename "${image_path}")
    local name="${filename%.*}"
    local page_dir="${DIST_DIR}/${name}"
    local og_image="${BASE_URL}/static/${filename}"

    mkdir -p "${page_dir}"

    cat > "${page_dir}/index.html" << EOF
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${name} - ${SITE_TITLE}</title>

    <!-- Open Graph -->
    <meta property="og:title" content="${name}">
    <meta property="og:description" content="${name}">
    <meta property="og:type" content="website">
    <meta property="og:url" content="${BASE_URL}/${name}/">
    <meta property="og:image" content="${og_image}">
    <meta property="og:image:width" content="1200">
    <meta property="og:image:height" content="630">

    <!-- Twitter Card -->
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="${name}">
    <meta name="twitter:description" content="${name}">
    <meta name="twitter:image" content="${og_image}">

    <!-- Discord -->
    <meta property="og:site_name" content="${SITE_TITLE}">

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            background: #1a1a2e;
            color: #eee;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            padding: 20px;
        }
        .container {
            max-width: 800px;
            width: 100%;
            text-align: center;
        }
        h1 {
            font-size: 1.5rem;
            margin-bottom: 20px;
            color: #fff;
        }
        .image-wrapper {
            background: #16213e;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.3);
        }
        img {
            max-width: 100%;
            height: auto;
            border-radius: 8px;
        }
        .back-link {
            margin-top: 20px;
            display: inline-block;
            color: #4da6ff;
            text-decoration: none;
        }
        .back-link:hover { text-decoration: underline; }
        .url-box {
            margin-top: 20px;
            background: #16213e;
            padding: 10px 15px;
            border-radius: 8px;
            font-family: monospace;
            font-size: 0.85rem;
            word-break: break-all;
            cursor: pointer;
        }
        .url-box:hover { background: #1f2b47; }
    </style>
</head>
<body>
    <div class="container">
        <h1>${name}</h1>
        <div class="image-wrapper">
            <img src="${BASE_URL}/static/${filename}" alt="${name}" loading="lazy">
        </div>
        <div class="url-box" onclick="navigator.clipboard.writeText('${BASE_URL}/${name}/')" title="Click to copy URL">
            ${BASE_URL}/${name}/
        </div>
        <a href="${BASE_URL}/" class="back-link">← Back to list</a>
    </div>
</body>
</html>
EOF
    echo "Generated: ${name}"
}

# Generate index page
generate_index() {
    local images=()

    for ext in png jpg jpeg gif webp svg; do
        while IFS= read -r -d '' file; do
            images+=("$file")
        done < <(find "${STATIC_DIR}" -maxdepth 1 -type f -iname "*.${ext}" -print0 2>/dev/null || true)
    done

    cat > "${DIST_DIR}/index.html" << 'HEADER'
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
HEADER

    cat >> "${DIST_DIR}/index.html" << EOF
    <title>${SITE_TITLE}</title>

    <meta property="og:title" content="${SITE_TITLE}">
    <meta property="og:description" content="Image gallery with OG preview support">
    <meta property="og:type" content="website">
    <meta property="og:url" content="${BASE_URL}/">
EOF

    # Use first image as default OG image if exists
    if [[ ${#images[@]} -gt 0 ]]; then
        local first_image=$(basename "${images[0]}")
        cat >> "${DIST_DIR}/index.html" << EOF
    <meta property="og:image" content="${BASE_URL}/static/${first_image}">
EOF
    fi

    cat >> "${DIST_DIR}/index.html" << 'EOF'
    <meta name="twitter:card" content="summary_large_image">

    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            min-height: 100vh;
            background: #1a1a2e;
            color: #eee;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            padding: 20px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        h1 {
            text-align: center;
            margin-bottom: 30px;
            font-size: 2rem;
        }
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 20px;
        }
        .card {
            background: #16213e;
            border-radius: 12px;
            overflow: hidden;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.4);
        }
        .card a {
            text-decoration: none;
            color: inherit;
            display: block;
        }
        .card-image {
            aspect-ratio: 16/9;
            overflow: hidden;
            background: #0f0f23;
        }
        .card-image img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }
        .card-content {
            padding: 15px;
        }
        .card-title {
            font-size: 1rem;
            font-weight: 600;
            margin-bottom: 8px;
        }
        .card-url {
            font-size: 0.75rem;
            color: #4da6ff;
            word-break: break-all;
            font-family: monospace;
        }
        .copy-btn {
            margin-top: 10px;
            padding: 6px 12px;
            background: #4da6ff;
            color: #000;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 0.8rem;
            width: 100%;
        }
        .copy-btn:hover { background: #3d8ed9; }
        .empty {
            text-align: center;
            padding: 60px 20px;
            color: #888;
        }
    </style>
</head>
<body>
    <div class="container">
EOF

    cat >> "${DIST_DIR}/index.html" << EOF
        <h1>${SITE_TITLE}</h1>
        <div class="grid">
EOF

    if [[ ${#images[@]} -eq 0 ]]; then
        cat >> "${DIST_DIR}/index.html" << 'EOF'
        </div>
        <div class="empty">
            <p>No images found. Add images to public/static/ directory.</p>
        </div>
EOF
    else
        for image_path in "${images[@]}"; do
            local filename=$(basename "${image_path}")
            local name="${filename%.*}"
            local page_url="${BASE_URL}/${name}/"

            cat >> "${DIST_DIR}/index.html" << EOF
            <div class="card">
                <a href="${page_url}">
                    <div class="card-image">
                        <img src="${BASE_URL}/static/${filename}" alt="${name}" loading="lazy">
                    </div>
                </a>
                <div class="card-content">
                    <div class="card-title">${name}</div>
                    <div class="card-url">${page_url}</div>
                    <button class="copy-btn" onclick="navigator.clipboard.writeText('${page_url}')">Copy URL</button>
                </div>
            </div>
EOF
        done

        echo "        </div>" >> "${DIST_DIR}/index.html"
    fi

    cat >> "${DIST_DIR}/index.html" << 'EOF'
    </div>
</body>
</html>
EOF
    echo "Generated: index.html"
}

# Main
echo "Building site..."
echo "Base URL: ${BASE_URL}"
echo ""

# Generate pages for each image
for ext in png jpg jpeg gif webp svg; do
    find "${STATIC_DIR}" -maxdepth 1 -type f -iname "*.${ext}" 2>/dev/null | while read -r image; do
        generate_image_page "${image}"
    done
done

# Generate index
generate_index

echo ""
echo "Build complete! Output: ${DIST_DIR}/"
