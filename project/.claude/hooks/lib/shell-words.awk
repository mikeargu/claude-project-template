# Separa un comando de shell en comandos simples, respetando comillas, escapes,
# comentarios, $( ), ` ` y heredocs. Imprime un comando por línea, con las palabras
# separadas por \037. No ejecuta ni expande nada. Marcas al inicio de una palabra:
#   \002  archivo de una redirección de entrada (< archivo)
#   \005  el comando recibe un heredoc; su cuerpo sale después en una línea \004
# Las redirecciones de salida se descartan.

function add(text) { word = word text; in_word = 1 }
function flush_word() {
  if (in_word && mark != "\003") {
    if (mark == "" && !quoted && (word == "{" || word == "}")) { in_word = 0; end_command() }
    else command = command (command == "" ? "" : "\037") mark word
  }
  word = ""; in_word = 0; mark = ""; quoted = 0
}
function end_command() {
  if (in_word) flush_word()
  if (command != "") print command
  command = ""
}
function push(type) {
  depth++
  s_type[depth] = type; s_quote[depth] = quote; s_word[depth] = word; s_in[depth] = in_word
  s_mark[depth] = mark; s_command[depth] = command; s_quoted[depth] = quoted
  quote = ""; word = ""; in_word = 0; mark = ""; command = ""; quoted = 0
}
function pop() {
  end_command()
  quote = s_quote[depth]; word = s_word[depth]; in_word = s_in[depth]
  mark = s_mark[depth]; command = s_command[depth]; quoted = s_quoted[depth]
  depth--
}
function backtick() { if (depth && s_type[depth] == "`") pop(); else push("`") }

# Lee el delimitador de << y devuelve cuántos caracteres ocupó.
function heredoc(rest,   start, c, q, name) {
  start = length(rest)
  heredocs++; strip_tabs[heredocs] = sub(/^-/, "", rest); sub(/^[ \t]+/, "", rest)
  while (rest != "") {
    c = substr(rest, 1, 1)
    if (q == "" && index(" \t;|&<>()", c)) break
    if (c == q) q = ""
    else if (q == "" && (c == "\"" || c == "\047")) q = c
    else if (c != "\\") name = name c
    rest = substr(rest, 2)
  }
  delimiter[heredocs] = name
  command = command (command == "" ? "" : "\037") "\005"
  return start - length(rest)
}

function redirect(line, i,   next1) {
  if (in_word && word !~ /^[0-9]+$/) flush_word()
  word = ""; in_word = 0
  next1 = substr(line, i + 1, 1)
  if (next1 == "(") { push("("); return i + 1 }
  if (substr(line, i, 3) == "<<<") { mark = "\003"; return i + 2 }
  if (substr(line, i, 2) == "<<") return i + 1 + heredoc(substr(line, i + 2))
  mark = (substr(line, i, 1) == "<" && next1 != "&") ? "\002" : "\003"
  return (next1 == ">" || next1 == "&" || next1 == "|") ? i + 1 : i
}

function scan(line,   i, n, c, next1) {
  n = length(line)
  for (i = 1; i <= n; i++) {
    c = substr(line, i, 1); next1 = substr(line, i + 1, 1)
    if (quote == "\047") { if (c == "\047") quote = ""; else add(c); continue }
    if (quote == "$") {
      if (c == "\\") { add(next1); i++ } else if (c == "\047") quote = ""; else add(c)
      continue
    }
    if (c == "\\") {
      if (i == n) return 1
      if (quote == "\"" && !index("\"\\$`", next1)) add(c next1); else add(next1)
      i++; continue
    }
    if (c == "`") { backtick(); continue }
    if (c == "$" && next1 == "(") { in_word = 1; push("("); i++; continue }
    if (quote == "\"") { if (c == "\"") quote = ""; else add(c); continue }

    if (c == "$" && next1 == "\047") { quote = "$"; quoted = 1; in_word = 1; i++ }
    else if (c == "\"" || c == "\047") { quote = c; quoted = 1; in_word = 1 }
    else if (c == "#" && !in_word) return 0
    else if (c == " " || c == "\t") { if (in_word) flush_word() }
    else if (c == "&" && next1 == ">") { flush_word(); i = redirect(line, i + 1) }
    else if (c == ";" || c == "|" || c == "&") end_command()
    else if (c == "(") push("(")
    else if (c == ")") { if (depth) pop(); else end_command() }
    else if (c == "<" || c == ">") i = redirect(line, i)
    else add(c)
  }
  return 0
}

reading {
  line = $0
  if (strip_tabs[reading]) sub(/^\t+/, "", line)
  if (line != delimiter[reading]) { body = body " " $0; next }
  print "\004" body; body = ""
  if (reading < heredocs) reading++; else reading = heredocs = 0
  next
}
{
  continued = scan($0)
  if (quote != "") { if (!continued) add(" ") }
  else if (!continued) { end_command(); if (heredocs) reading = 1 }
}
END {
  if (reading) print "\004" body
  while (depth) pop()
  end_command()
}
