xquery version "3.1";

module namespace st="http://xquery.weber-gesamtausgabe.de/modules/str-tests";

declare namespace test="http://exist-db.org/xquery/xqsuite";
declare namespace tei="http://www.tei-c.org/ns/1.0";
declare namespace mei="http://www.music-encoding.org/ns/mei";
import module namespace str="http://xquery.weber-gesamtausgabe.de/modules/str" at "../xquery/str.xqm";

declare 
    %test:args("D'Alembert, Jean-Baptiste") %test:assertEquals("Jean-Baptiste D'Alembert")
    %test:args("Orville, Philipp d'")       %test:assertEquals("Philipp d’Orville")
    %test:args("Heinrich L’Estocq")         %test:assertEquals("Heinrich L’Estocq")
    %test:args("L’Estocq, Heinrich")        %test:assertEquals("Heinrich L’Estocq")
    %test:args("Ordoñez, Carlos d'")        %test:assertEquals("Carlos d’Ordoñez")
    %test:args("Caroline, geb. Gräfin Clary Aldringen, verw. Gräfin Wurmbrand")        %test:assertEquals("Caroline, geb. Gräfin Clary Aldringen, verw. Gräfin Wurmbrand")
    function st:test-print-forename-surname($name as xs:string) as xs:string {
        str:print-forename-surname($name)
};

declare
    %test:args("Ernst Theodor Amadeus Hoffmann") %test:assertEquals("E. T. A. Hoffmann")
    %test:args("Hoffmann") %test:assertEquals("Hoffmann")
    %test:args("") %test:assertEquals("")
    function st:test-shorten-fullnames($name as xs:string?) as xs:string? {
        str:shorten-fullnames($name)
};

declare
    %test:args("one two three", 7) %test:assertEquals("one …")
    %test:args("one two three", 2) %test:assertEquals("on …")
    %test:args("  one  two  three", 2) %test:assertEquals("on …")
    %test:args("one  two three", 7) %test:assertEquals("one …")
    %test:args(" one  two ", 20) %test:assertEquals("one two")
    %test:args("one two", 7) %test:assertEquals("one …")
    %test:arg("string")
    %test:arg("maxLength", 7) %test:assertEmpty
    function st:test-shorten-text-2-arity($string as xs:string?, $maxLength as xs:integer) as xs:string? {
    str:shorten-text($string, $maxLength)
};

declare
    %test:args("one two three", 7, "true") %test:assertEquals("one …")
    %test:args("one two three", 2, "false") %test:assertEquals("on…")
    %test:args("one  two three", 7, "true") %test:assertEquals("one …")
    %test:args("one  two three", 6, "false") %test:assertEquals("one tw…")
    %test:args(" one  two ", 20, "true") %test:assertEquals("one two")
    %test:args("one two", 7, "true") %test:assertEquals("one …")
    %test:arg("string")
    %test:arg("wordBoundary", "true")
    %test:arg("maxLength", 7) %test:assertEmpty
    function st:test-shorten-text-3-arity($string as xs:string?, $maxLength as xs:integer, $wordBoundary as xs:boolean) as xs:string? {
        str:shorten-text($string, $maxLength, $wordBoundary)
};

declare
    %test:args("one two three", 7, "true", "…") %test:assertEquals("one…")
    %test:args("one two three", 2, "false", "…") %test:assertEquals("on…")
    %test:args("one  two three", 7, "true", "...") %test:assertEquals("one...")
    %test:args("one  two three", 6, "false", "…") %test:assertEquals("one tw…")
    %test:args(" one  two ", 20, "true", "…") %test:assertEquals("one two")
    %test:args("one two", 7, "true", "...") %test:assertEquals("one...")
    %test:args("one two", 1, "true", "foobar") %test:assertEquals("ofoobar")
    %test:args("one two", 1, "false", "foobar") %test:assertEquals("ofoobar")
    %test:arg("string")
    %test:arg("wordBoundary", "true")
    %test:arg("maxLength", 7)
    %test:arg("ellipsis", "…") %test:assertEmpty
    function st:test-shorten-text-4-arity($string as xs:string?, $maxLength as xs:integer, $wordBoundary as xs:boolean, $ellipsis as xs:string) as xs:string? {
        str:shorten-text($string, $maxLength, $wordBoundary, $ellipsis)
};

declare 
    %test:args("Ordoñez, Carlos d'")        %test:assertEquals("Ordonez, Carlos d'")
    %test:args("Heinrich L’Estocq")         %test:assertEquals("Heinrich L’Estocq")
    %test:args("Abū al-Ḥasan Khān")         %test:assertEquals("Abu al-Hasan Khan")
    %test:args("Štěpánek, Jan Nepomuk")     %test:assertEquals("Stepanek, Jan Nepomuk")
    %test:arg("str", "Méhul", "Müller")      %test:assertEquals("Mehul", "Muller")
    function st:test-strip-diacritics($str as xs:string*) as xs:string* {
        str:strip-diacritics($str)
};

declare 
    %test:args("Frankfurt/Main")            %test:assertEquals("Frankfurt\/Main")
    %test:args("(Frankfurt (Main)")         %test:assertEquals("\(Frankfurt \(Main\)")
    %test:args("(Frankfurt am Main")        %test:assertEquals("\(Frankfurt am Main")
    %test:args("Kan[n] das{]]")             %test:assertEquals("Kan\[n\] das\{\]\]")
    %test:args("?wo? was??")                %test:assertEquals("\?wo\? was\?\?")
    %test:args("Madrid|Mailand")            %test:assertEquals("Madrid\|Mailand")
    %test:args("|")                         %test:assertEquals("\|")
    function st:test-escape-lucene-special-characters($str as xs:string) as xs:string {
        str:escape-lucene-special-characters($str)
};

declare 
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0"><space unit="chars" quantity="5"/>Wenn ich nicht an <hi rend="underline" n="1">Sie</hi> schriebe, meine gute liebe <persName key="A001069">Amalie</persName>, so würde ich mit Entschuldigungen über mein langes Stillschweigen anfangen.</p>', 'de') 
    %test:assertEquals("Wenn ich nicht an ", "Sie", " schriebe, meine gute liebe ", "Amalie", ", so würde ich mit Entschuldigungen über mein langes Stillschweigen anfangen.")
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0">nehmlich über jenes Stillschweigen <subst><del rend="overwritten">daß</del><add place="inline">das</add></subst> dem andern die Handgreiflichen Beweise versagt.</p>', 'de') 
    %test:assertEquals("nehmlich über jenes Stillschweigen ", "das", " dem andern die Handgreiflichen Beweise versagt.")
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0">testing <q>quotation</q> in text.</p>', 'de') 
    %test:assertEquals("testing ", "„quotation“", " in text.")
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0">testing choice with <choice><orig>orig</orig><reg>reg</reg></choice> in text.</p>', 'de') 
    %test:assertEquals("testing choice with ", "reg", " in text.")
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0">testing choice with <choice><sic>sic</sic><corr>corr</corr></choice> in text.</p>', 'de') 
    %test:assertEquals("testing choice with ", "corr", " in text.")
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0">te escribo en <choice><sic>Ingles</sic><corr>Inglés</corr></choice> <choice><sic>por que</sic><corr>porque</corr></choice> mi <choice><sic>Español</sic><corr>español</corr></choice> está demasiado limitado como vocabulario,</p>','de')
    %test:assertEquals("te escribo en ", "Inglés", " ", "porque", " mi ", "español", " está demasiado limitado como vocabulario,")
    %test:args('<p xmlns="http://www.tei-c.org/ns/1.0">Dieser Text enthält ein <sic>einzelnes</sic> sic.</p>','de')
    %test:assertEquals("Dieser Text enthält ein ", "einzelnes", " sic.")
    function st:test-txtFromTEI($elem as element(), $lang as xs:string) as xs:string* {
        str:txtFromTEI($elem, $lang)
};
