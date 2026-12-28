# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
"""Exercise the app's actual Swift rule without opening Keychain or app state."""
import subprocess,tempfile
from pathlib import Path
src=(Path(__file__).resolve().parents[1]/'Source/main.swift').read_text()
rule=src[src.index('struct SiteLogin:'):src.index('\n}',src.index('struct SiteLogin:'))+2]
with tempfile.TemporaryDirectory() as temp:
 p=Path(temp)/'test.swift'
 p.write_text('import Foundation\n'+rule+"""
func check(_ pattern:String,_ url:String,_ expected:Bool){
 let ok=SiteLogin(pattern:pattern,user:"test").matches(URL(string:url)!)
 precondition(ok==expected,pattern+" "+url)
}
let r="example.org/Files"
check(r,"https://EXAMPLE.org:443/Files/a",true)
for u in ["ftp://example.org/Files","https://example.org:444/Files","https://sub.example.org/Files","https://example.org/Files2","https://example.org/files","https://example.org/Files/../else","https://example.org/Files/%2e%2e/else"]{check(r,u,false)}
check("*.example.org","https://a.example.org/x",true)
check("*.example.org","https://example.org/x",false)
check("ftp://example.org","ftp://example.org:21/x",true)
check("http://example.org","https://example.org",false)
print("PASS site login scope")
""")
 subprocess.run(['swift','-module-cache-path',temp,str(p)],check=True)
