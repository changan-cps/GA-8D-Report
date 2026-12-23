#!/bin/sh
# Builds index.html for GitHub Pages: the page from 8d-report.html plus the runtimes.
#   config.js filled in  -> shared-shim.js: reports shared through Supabase.
#   config.js left empty -> standalone-shim.js: reports kept in this browser only.
# config.js is loaded as its own file, with a version taken from its content,
# so a browser never keeps using an outdated copy after config.js changes.
# version.txt holds this build's id. GitHub lets browsers keep index.html for up to 10 minutes,
# so the page asks for version.txt (never cached) and moves itself to the new build when there is one.
# After editing any of these files, run this again and commit index.html and version.txt too.
set -e
CFGV=$(md5sum config.js | cut -c1-8)
BUILD=$(cat 8d-report.html shared-shim.js standalone-shim.js config.js | md5sum | cut -c1-10)
printf '%s\n' "$BUILD" > version.txt
UPD='<script>window.GA8D_BUILD="%s";(function(){var B=window.GA8D_BUILD,first=true;
function go(v){var u=new URL(location.href);u.searchParams.set("v",v);location.replace(u.toString())}
function offer(v){if(document.getElementById("ga8d-new"))return;var d=document.createElement("div");d.id="ga8d-new";d.setAttribute("role","status");
d.style.cssText="position:fixed;left:50%%;bottom:16px;transform:translateX(-50%%);z-index:60;background:#17212e;color:#fff;border-radius:10px;padding:10px 12px 10px 16px;display:flex;gap:12px;align-items:center;font:14px/1.4 system-ui,sans-serif;box-shadow:0 6px 24px rgba(0,0,0,.25)";
d.innerHTML="<span>A new version of the 8D site is ready.</span><button type=\\"button\\" style=\\"font:inherit;font-weight:600;border:0;border-radius:6px;padding:6px 12px;cursor:pointer\\">Reload</button>";
d.querySelector("button").onclick=function(){go(v)};document.body.appendChild(d)}
function check(){fetch("version.txt?t="+Date.now(),{cache:"no-store"}).then(function(r){return r.ok?r.text():""}).then(function(v){v=String(v).trim();
if(!/^[0-9a-f]{6,40}$/.test(v)||v===B)return;var k="ga8d-moved-"+v,seen=false;try{seen=!!sessionStorage.getItem(k);sessionStorage.setItem(k,"1")}catch(e){}
if(first&&!seen)go(v);else offer(v)}).catch(function(){}).then(function(){first=false})}
check();document.addEventListener("visibilitychange",function(){if(!document.hidden)check()});setInterval(check,600000)})()</script>'
{
  printf '<!doctype html>\n<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><style>:root{color-scheme:light}body{margin:0}img{max-width:100%%}[hidden]{display:none!important}</style>'
  printf "$UPD" "$BUILD" | tr -d '\n'
  printf '<script src="config.js?v=%s"></script></head><body>\n' "$CFGV"
  awk 'BEGIN{done=0} /^<script>$/ && !done {print "<script>"; while((getline line < "shared-shim.js")>0) print line; print "</script>"; print "<script>"; while((getline line < "standalone-shim.js")>0) print line; print "</script>"; done=1} {print}' 8d-report.html
  printf '\n</body></html>\n'
} > index.html
echo "index.html built (build $BUILD, config v$CFGV)"
