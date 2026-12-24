-- docxをMicrosoft WordでPDFに書き出すスクリプト（macOS専用）。PDFは、docxと同じ場所に同じ名前で保存する
-- 使い方: osascript config/_pdf.applescript /絶対パス/output/file.docx
-- docxは、Wordの一時フォルダーに複製してから開き、PDFもそこに書き出してから移す
-- （Wordは、アクセスを許可されていない場所のファイルを開くときと保存するときに、確認のダイアログを出して止まる）
-- 目次のページ番号は、書き出す前にフィールドを更新して入れる
on run argv
	set docxPath to item 1 of argv
	set pdfPath to (text 1 thru -6 of docxPath) & ".pdf"
	set workFolder to (POSIX path of (path to home folder)) & "Library/Containers/com.microsoft.Word/Data/tmp/"
	set workDocx to workFolder & "paper-template-export.docx"
	set workPdf to workFolder & "paper-template-export.pdf"
	do shell script "cp -f " & quoted form of docxPath & " " & quoted form of workDocx
	tell application "Microsoft Word"
		open file name workDocx
		set exported to active document
		repeat with aField in (get every field of exported)
			update field aField
		end repeat
		save as exported file name workPdf file format format PDF
		close active document saving no
	end tell
	do shell script "mv -f " & quoted form of workPdf & " " & quoted form of pdfPath & " && rm -f " & quoted form of workDocx
	return pdfPath
end run
