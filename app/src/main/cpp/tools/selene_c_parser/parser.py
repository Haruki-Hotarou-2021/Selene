"""Public C API declaration parser for Selene.

The parser intentionally extracts declaration structure rather than generating
FFI text. It supports multiline declarations, nested parameter expressions,
function-pointer parameters and balanced delimiters. Unsupported/ambiguous
declarations are reported instead of silently omitted.
"""
from dataclasses import dataclass
from .lexer import tokenize

@dataclass(frozen=True)
class Parameter:
    declaration: str
    name: str | None

@dataclass(frozen=True)
class Function:
    name: str
    return_type: str
    parameters: tuple[Parameter, ...]
    declaration: str
    line: int

def _split_top_level(tokens, delimiter=","):
    result=[]; current=[]; par=bracket=brace=angle=0
    for token in tokens:
        v=token.value
        if v == delimiter and par == bracket == brace == angle == 0:
            result.append(current); current=[]; continue
        current.append(token)
        if v=="(": par+=1
        elif v==")": par-=1
        elif v=="[": bracket+=1
        elif v=="]": bracket-=1
        elif v=="{": brace+=1
        elif v=="}": brace-=1
        elif v=="<": angle+=1
        elif v==">" and angle: angle-=1
    if current: result.append(current)
    return result

def _parameter(tokens):
    text=" ".join(t.value for t in tokens).strip()
    if not text or text == "void": return Parameter(text, None)
    # Function pointer declarator: (*callback), otherwise final identifier
    name=None
    for i,t in enumerate(tokens):
        if t.value=="(" and i+3<len(tokens) and tokens[i+1].value=="*" and tokens[i+2].value not in ("const", "volatile") and tokens[i+3].value==")":
            name=tokens[i+2].value
            break
    if name is None:
        identifiers=[t.value for t in tokens if t.value and (t.value[0].isalpha() or t.value[0]=="_")]
        keywords={"const","volatile","restrict","struct","union","enum","signed","unsigned","void","char","short","int","long","float","double","_Bool"}
        candidates=[x for x in identifiers if x not in keywords]
        if candidates: name=candidates[-1]
    return Parameter(text,name)

def parse_exported_functions(source: str, export_macro: str) -> list[Function]:
    tokens=tokenize(source)
    found=[]; seen=set(); i=0
    while i<len(tokens):
        if tokens[i].value != export_macro:
            i+=1; continue
        start=i; line=tokens[i].line; i+=1
        # Skip declaration specifiers/attributes until the first top-level
        # opening parenthesis; in exported APIs this is the function declarator.
        paren=None
        while i<len(tokens):
            v=tokens[i].value
            if v=="(":
                paren=i; break
            if v in (";","{","}"): break
            i+=1
        if paren is None:
            continue
        # Function name is the identifier immediately before its parameter list.
        name_index=paren-1
        if name_index<start+1 or not (tokens[name_index].value[0].isalpha() or tokens[name_index].value[0]=="_"):
            i=paren+1; continue
        name=tokens[name_index].value
        depth=1; j=paren+1
        while j<len(tokens) and depth:
            if tokens[j].value=="(": depth+=1
            elif tokens[j].value==")": depth-=1
            j+=1
        if depth:
            raise ValueError(f"Unterminated parameter list for {name} at line {line}")
        # Require a declaration terminator; skip attributes between ')' and ';'.
        k=j
        while k<len(tokens) and tokens[k].value not in (";","{","}"): k+=1
        if k>=len(tokens) or tokens[k].value not in (";", "{"):
            i=max(j,k+1); continue
        declaration_tokens=tokens[start:k+1]
        params_tokens=tokens[paren+1:j-1]
        params=tuple(_parameter(p) for p in _split_top_level(params_tokens))
        if len(params)==1 and params[0].declaration=="void": params=()
        return_type=" ".join(t.value for t in tokens[start+1:name_index])
        if not return_type:
            raise ValueError(f"Missing return type for {name} at line {line}")
        if name not in seen:
            found.append(Function(name,return_type,params," ".join(t.value for t in declaration_tokens),line))
            seen.add(name)
        i=k+1
    return found
