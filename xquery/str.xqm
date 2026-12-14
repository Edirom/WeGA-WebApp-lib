xquery version "3.1" encoding "UTF-8";

(:~
 : XQuery module for manipulating strings
~:)
module namespace str="http://xquery.weber-gesamtausgabe.de/modules/str";

declare namespace tei="http://www.tei-c.org/ns/1.0";
declare namespace mei="http://www.music-encoding.org/ns/mei";

import module namespace functx="http://www.functx.com";

(:~
 : Normalizes a given string
 : In addition to fn:normalize-space() this function treats non-breaking-spaces etc. as whitespace 
 :
 : @author Peter Stadler
 : @param $string the string to normalize
 : @return xs:string
 :)
declare function str:normalize-space($string as xs:string?) as xs:string {
    normalize-unicode(
        normalize-space(
            replace(
                (: diverse Control Codes entsorgen, siehe https://en.wikipedia.org/wiki/List_of_Unicode_characters :)
                replace($string, '&#27;|&#127;|&#128;', ''),
                (: diversen Whitespace entsorgen, siehe https://en.wikipedia.org/wiki/Whitespace_character :)
                '&#160;|&#8194;|&#8195;|&#8201;', ' '
            )
        )
    )
};

(:~
 : Joins path elements with a forward slash
 : In addition to string-join this function also takes care of double slashes
 :
 : @author Peter Stadler
 : @param $segs the path elements to join
 : @return the joined path as xs:string, the empty string when $segs was the empty sequence
 :)
declare function str:join-path-elements($segs as xs:string*) as xs:string {
    replace(replace(string-join($segs, '/'), '/+' , '/'), '\s+', '_')
};

(:~ 
 : Print forename surname by simply checking for a comma and reversing the tokens at this point
 :
 : @param $name the name as a simple string
 : @author Peter Stadler
 : @return xs:string
 :)
declare function str:print-forename-surname($name as xs:string?) as xs:string? {
    let $clearName := str:normalize-space($name)
    return
        if(functx:number-of-matches($clearName, ',') eq 1)
        then tokenize($clearName, ',') => reverse() => string-join(' ') => normalize-space() => replace("\sd[’']\s", " d’") (: bei Namensteil "d’" kein folgendes Leerzeichen :)
        else $clearName
};

(:~
 : Shortens all name tokens except the last to their initials
 :
 : @param $name the full name to shorten
 : @return the name with initials and the final token
 :)
declare function str:shorten-fullnames($name as xs:string) as xs:string {
    let $tokens := tokenize($name, ' ')
    let $count := count($tokens)
    let $forenames := for $forename at $i in $tokens
                      where $i lt $count
                      return substring($forename, 1, 1) || '.'
    let $surname := subsequence($tokens, $count, 1)
    return
        if(count($tokens) gt 1) then
            string-join(($forenames, $surname), ' ')
        else
            $name
};

(:~ 
 : Surround a string with typographic double quotes
 :
 : @param $str the string to enquote
 : @param $lang the language switch (en|de)
 : @author Peter Stadler
 : @return a single string if the input was a single string, a sequence of strings if the input was a sequence (where the quotes are then the first and the last item) 
 :)
declare function str:enquote($str as xs:string*, $lang as xs:string) as xs:string* {
    if(count($str) = 1) then 
        switch ($lang)
        case 'de' return concat('&#x201E;', $str, '&#x201C;')
        case 'en' return concat('&#x201C;', $str, '&#x201D;')
        default return concat('&quot;', $str, '&quot;')
    else if(count($str) gt 1) then 
        switch ($lang)
        case 'de' return ('&#x201E;', $str, '&#x201C;')
        case 'en' return ('&#x201C;', $str, '&#x201D;')
        default return ('&quot;', $str, '&quot;')
    else ()
};

(:~ 
 : Surround a string with typographic single quotes
 :
 : @param $str the string to enquote
 : @param $lang the language switch (en|de)
 : @author Peter Stadler
 : @return a single string if the input was a single string, a sequence of strings if the input was a sequence (where the quotes are then the first and the last item) 
 :)
declare function str:enquote-single($str as xs:string*, $lang as xs:string) as xs:string* {
    if(count($str) = 1) then 
        switch ($lang)
        case 'de' return concat('&#x201A;', $str, '&#x2018;')
        case 'en' return concat('&#x2018;', $str, '&#x2019;')
        default return concat('&#x0027;', $str, '&#x0027;')
    else if(count($str) gt 1) then 
        switch ($lang)
        case 'de' return ('&#x201A;', $str, '&#x2018;')
        case 'en' return ('&#x2018;', $str, '&#x2019;')
        default return ('&#x0027;', $str, '&#x0027;')
    else ()
};

(:~
 : Print teaser text of max length while truncating at word border
 : This is a convenience function for str:shorten-text#4 with default values for `$wordBoundary` and `$ellipsis`
 :
 : @param $string the string to truncate
 : @param $maxLength the max length of the returned string
 : @return the shortened string, or the original string if it fits in exact-character mode
:)
declare function str:shorten-text($string as xs:string?, $maxLength as xs:integer) as xs:string? {
    str:shorten-text($string, $maxLength, true(), ' …')
};

(:~
 : Shortens a string either at a word boundary or at an exact character limit.
 : When $wordBoundary is false, the ellipsis is included in $maxLength
 : unless the ellipsis itself exceeds that length.
 : This is a convenience function for str:shorten-text#4 with default value for `$ellipsis`
 :
 : @param $string the string to truncate
 : @param $maxLength the maximum length of the returned string
 : @param $wordBoundary whether to preserve the last complete word
 : @return the shortened string, or the original string if it fits in exact-character mode
 :)
declare function str:shorten-text($string as xs:string?, $maxLength as xs:integer, $wordBoundary as xs:boolean) as xs:string? {
    if($wordBoundary)
    then str:shorten-text($string, $maxLength, $wordBoundary, ' …')
    else str:shorten-text($string, $maxLength, $wordBoundary, '…')
};

(:~
 : Shortens a string either at a word boundary or at an exact character limit.
 : When $wordBoundary is false, the ellipsis is included in $maxLength
 : unless the ellipsis itself exceeds that length.
 : The ellipsis can be set in $ellipsis for either mode.
 : Word-boundary mode normalizes whitespace and truncates when the normalized
 : string reaches $maxLength, including when its length equals $maxLength.
 :
 : @param $string the string to truncate
 : @param $maxLength the maximum length of the returned string
 : @param $wordBoundary whether to preserve the last complete word
 : @param $ellipsis the ellipsis to use in exact-character mode
 : @return the shortened string, or the original string if it fits in exact-character mode
 :)
declare function str:shorten-text($string as xs:string?, $maxLength as xs:integer, $wordBoundary as xs:boolean, $ellipsis as xs:string) as xs:string? {
    if(exists($string) and $wordBoundary) then
        let $delimiterRegex := '[\s\.,!\?\+-;]'
        let $maxString := substring(normalize-space($string), 1, $maxLength)
        return
            if(string-length($maxString) lt $maxLength) then $maxString
            else concat(functx:substring-before-last-match($maxString, $delimiterRegex), $ellipsis)
    else if(string-length(normalize-space($string)) gt $maxLength)
    then substring(normalize-space($string), 1, $maxLength) || $ellipsis
    else $string
};

(:~
 : A simple shortcut to str:shorten-text() for creating teaser texts from TEI documents
 :
 : @param $nodes the TEI nodes that make up the text to be truncated
 : @param $maxLength the max length of the returned string
 : @param $lang the language switch (en|de)
 : @return xs:string 
~:)
declare function str:shorten-TEI($nodes as node()*, $maxLength as xs:integer, $lang as xs:string) as xs:string {
    let $strings := $nodes ! string-join(str:txtFromTEI(., $lang), '')
    return
        str:shorten-text(string-join($strings, ' '), $maxLength)
};

(:~
 : Creates a simple text version of a TEI document (or fragment)
 : by resolving choices, substitutions and removing notes
 : (used for e.g. wordOfTheDay and several titles)
 :
 : @param $nodes the nodes to transform
~:)
declare function str:txtFromTEI($nodes as node()*, $lang as xs:string) as xs:string* {
    for $node in $nodes
    return
        typeswitch($node)
        case element(tei:forename) return 
        	if($node/@cert) then ($node/child::node() ! str:txtFromTEI(., $lang), '(?)') 
        	else $node/child::node() ! str:txtFromTEI(., $lang)
        case element(tei:del) return ()
        case element(tei:orig) return ()
        case element(tei:sic) return if($node/parent::tei:choice) then() else($node)
        case element(tei:subst) return $node/child::element() ! str:txtFromTEI(., $lang)
        case element(tei:choice) return $node/child::element() ! str:txtFromTEI(., $lang)
        case element(tei:app) return ($node/tei:lem, $node/tei:rdg)[1] ! str:txtFromTEI(., $lang)
        case element(tei:note) return ()
        case element(tei:lb) return 
            if($node[@type='inWord']) then ()
            else '&#10;'
        case element(tei:pb) return 
            if($node[@type='inWord']) then ()
            else ' '
        case element(tei:q) return str:enquote(($node/child::node() ! str:txtFromTEI(., $lang)), $lang)
        case element(tei:quote) return 
            if($node[@rend='double-quotes']) then str:enquote(($node/child::node() ! str:txtFromTEI(., $lang)), $lang)
            else str:enquote-single(($node/child::node() ! str:txtFromTEI(., $lang)), $lang)
        case element(tei:supplied) return ('[', $node/child::node() ! str:txtFromTEI(., $lang), ']') 
        case text() return replace($node, '\n+', ' ')
        case document-node() return $node/child::node() ! str:txtFromTEI(., $lang) 
        case processing-instruction() return ()
        case comment() return ()
        default return $node/child::node() ! str:txtFromTEI(., $lang)
};

(:~ 
 : Sanitize user input
 : cf. http://www.balisage.net/Proceedings/vol7/html/Vlist02/BalisageVol7-Vlist02.html
 :
 : @param $str the input string
 : @return the sanitized string
 :)
declare function str:sanitize($str as xs:string) as xs:string {
(: Das wird wohl intern schon berücksichtigt?! Jedenfalls bringt die doppelte(?) Kodierung hier nur Probleme    :)
   (:if(contains($str, '&amp;')) then str:sanitize(replace($str, '&amp;', '&amp;amp;'))
   else if(contains($str, '''')) then str:sanitize(replace($str, '''', '&amp;apos;'))
   else if(contains($str, '""')) then str:sanitize(replace($str, '""', '&amp;quot;'))
   else if(contains($str, '<')) then str:sanitize(replace($str, '<', '&amp;lt;'))
   else if(contains($str, '{')) then str:sanitize(replace($str, '{', '{{'))
   else if(contains($str, '}')) then str:sanitize(replace($str, '}', '}}'))
   else :)
   (: set a maximum length :)
   fn:substring($str, 1, 64)
};

(:~
 : Escape special characters in lucene query strings
 : See http://lucene.apache.org/core/4_0_0/queryparser/org/apache/lucene/queryparser/classic/package-summary.html#Escaping_Special_Characters
 : NB: only the characters "/|?{}()[]" are currently being replaced
 :
 : @param $str the input string in which to replace Lucene special characters
 : @return string with replaced characters 
 :)
declare function str:escape-lucene-special-characters($str as xs:string) as xs:string {
    (: found no better way to catch initial escape characters (e.g. '{Hamburg') 
        but to prefix the string with a dummy character "_" and remove this character afterwards :) 
    if(matches('_' || $str, '[^\\]/')) then replace('_' || $str, '([^\\])/', '$1\\/') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\|')) then replace('_' || $str, '([^\\])\|', '$1\\|') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\[')) then replace('_' || $str, '([^\\])\[', '$1\\[') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\]')) then replace('_' || $str, '([^\\])\]', '$1\\]') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\{')) then replace('_' || $str, '([^\\])\{', '$1\\{') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\}')) then replace('_' || $str, '([^\\])\}', '$1\\}') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\(')) then replace('_' || $str, '([^\\])\(', '$1\\(') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\)')) then replace('_' || $str, '([^\\])\)', '$1\\)') => substring(2) => str:escape-lucene-special-characters()
    else if(matches('_' || $str, '[^\\]\?')) then replace('_' || $str, '([^\\])\?', '$1\\?') => substring(2) => str:escape-lucene-special-characters()
    else $str
};


declare function str:list($items as xs:string*, $lang as xs:string, $maxLength as xs:integer, $get-language as function() as xs:string) as xs:string? {
    let $count := count($items)
    return
        if($count le 2) then string-join($items, ', ')
        else string-join(subsequence($items, 1, $count -1), ', ') || ' ' || $get-language('and', $lang) || ' ' || $items[$count]
};

(:~
 : create a flattened version of strings without diacritics, e.g. "Méhul" --> "Mehul"
 : see http://exist.2174344.n4.nabble.com/stripping-diacritics-with-fn-normalize-unicode-tp4657960.html
 :
 : @param $str the input strings to flatten
 : @return the flattened strings
~:)
declare function str:strip-diacritics($str as xs:string*) as xs:string* {
    for $i in $str
    return replace(normalize-unicode($i, 'NFKD'),  '[\p{M}]', '')
};
