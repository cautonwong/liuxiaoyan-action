extends RefCounted
const T=preload("res://scripts/design_tokens.gd")
const CARD_ORIGIN=Vector2(32,154)
const CUSTOM=preload("res://scripts/custom_book_ui.gd")
const TITLES={"zk":"中考英语","gk":"高考英语","cet4":"大学英语四级","cet6":"大学英语六级","ky":"考研英语"}
const CODES={"zk":"中考","gk":"高考","cet4":"CET / 04","cet6":"CET / 06","ky":"POSTGRAD"}
const NOTES={"zk":"初中阶段常用词汇","gk":"高中阶段常用词汇","cet4":"从基础词汇开始，建立日常积累。","cet6":"扩展词汇范围，巩固辨析与拼写。","ky":"面向考研词汇标签的系统学习。"}
const PAGE_SIZE=5
const SUBJECTS=[["english","英语"],["yuwen","语文"],["math","数学"],["other","其他"]]
const SUBJECT_LABELS={"english":"英语","yuwen":"语文","math":"数学","other":"其他"}
const UNNUMBERED_P1=["cn_boer_cz_yuwen","cn_zyb_cz_yuwen","cn_linyushan_gz_yuwen"]
const HANDBOOK_LABELS={
	"cn_xes_gk_yuwen":"学而思高语",
	"cn_bianxiezu_yuwen":"编写组语文",
	"cn_lixilan_zx_yuwen":"李锡澜中语",
	"cn_caoweinian_gz_yuwen":"曹慰年高语",
	"cn_caoweinian_cz_yuwen":"曹慰年初语",
	"cn_zhangrenxian_cz_yuwen":"张仁贤初语",
	"cn_wuzhiqiang_gz_yuwen":"吴志强高语",
	"cn_xuejinxing_gz_yuwen":"薛金星高语",
	"cn_zyb_cz_math":"作业帮初数",
	"cn_boer_cz_yuwen":"博尔初语",
	"cn_denghuachang_shiyong":"实用语文",
	"cn_dingyue_cz_yuwen":"丁越初语",
	"cn_congshu_cz_yuwen":"丛书初语",
	"cn_zyb_cz_yuwen":"作业帮初语",
	"cn_linyushan_gz_yuwen":"林玉山高语",
	"cn_xes_gk_math":"学而思高数",
}
const MOBILE_LABELS={
	"cn_xes_gk_yuwen":"学而思语",
	"cn_bianxiezu_yuwen":"编写组",
	"cn_lixilan_zx_yuwen":"李锡澜",
	"cn_caoweinian_gz_yuwen":"曹高语",
	"cn_caoweinian_cz_yuwen":"曹初语",
	"cn_zhangrenxian_cz_yuwen":"张仁贤",
	"cn_wuzhiqiang_gz_yuwen":"吴志强",
	"cn_xuejinxing_gz_yuwen":"薛金星",
	"cn_zyb_cz_math":"作业帮数",
	"cn_boer_cz_yuwen":"博尔语",
	"cn_denghuachang_shiyong":"实用语",
	"cn_dingyue_cz_yuwen":"丁越语",
	"cn_congshu_cz_yuwen":"丛书语",
	"cn_zyb_cz_yuwen":"作业帮",
	"cn_linyushan_gz_yuwen":"林玉山",
	"cn_xes_gk_math":"学而思",
}

static func book_subject(book_or_id) -> String:
	var id=str(book_or_id.id) if book_or_id is Dictionary else str(book_or_id)
	var name=str(book_or_id.get("name","")) if book_or_id is Dictionary else ""
	if id in ["zk","gk","cet4","cet6","ky"]:return "english"
	if id.find("math")>=0 or name.find("数学")>=0:return "math"
	if id.find("yuwen")>=0 or id.find("shiyong")>=0 or name.find("语文")>=0:return "yuwen"
	return "other"

static func book_by_id(h,id:String) -> Dictionary:
	for book in h.data.books:
		if book.id==id:return book
	return {}

static func subject_books(h,subject:String) -> Array:
	return h.data.books.filter(func(book):return book_subject(book)==subject)

static func page_books(h,subject:String,page:int) -> Array:
	var books=subject_books(h,subject)
	var start=maxi(0,page*PAGE_SIZE)
	return books.slice(start,mini(start+PAGE_SIZE,books.size()))

static func page_count(h,subject:String) -> int:
	return maxi(1,int(ceil(float(subject_books(h,subject).size())/PAGE_SIZE)))

static func book_page_of(h,id:String) -> int:
	var target=book_by_id(h,id)
	var subject=book_subject(target if not target.is_empty() else id)
	var books=subject_books(h,subject)
	for i in books.size():
		if books[i].id==id:return int(i/PAGE_SIZE)
	return 0

static func book_base_id(id:String) -> String:
	var at=id.rfind("_p")
	if at>=0 and id.substr(at+2).is_valid_int():
		return id.substr(0,at)
	return id

static func book_part(id:String) -> String:
	var at=id.rfind("_p")
	if at>=0:
		var suffix=id.substr(at+2)
		if suffix.is_valid_int():return "P"+str(int(suffix))
	if id in UNNUMBERED_P1:return "P1"
	return ""

static func short_book_label(book:Dictionary,compact:bool=false) -> String:
	var id=str(book.id);var name=str(book.name);var part=book_part(id)
	var base_id=book_base_id(id)
	var table=MOBILE_LABELS if compact else HANDBOOK_LABELS
	if table.has(base_id):
		var short_mapped=str(table[base_id])
		return short_mapped+("·"+part if not part.is_empty() else "")
	var short=name
	var cut=short.find("第")
	if cut>0:short=short.substr(0,cut)
	var paren=short.find("（")
	if paren>0:
		var close=short.find("）",paren)
		var inner=short.substr(paren+1,close-paren-1) if close>paren else ""
		if inner.is_empty() or inner=="全册":short=short.substr(0,paren)
		else:short=inner
	else:
		var dot=short.find("·")
		if dot>0:short=short.substr(0,dot)
	var max_base=(3 if not part.is_empty() else 6) if compact else (5 if not part.is_empty() else 8)
	if short.length()>max_base:short=short.substr(0,max_base)
	return short+("·"+part if not part.is_empty() else "")

static func open(h) -> void:
	var id=str(h.data.bookSettings.selected)
	var current=book_by_id(h,id)
	var subject=book_subject(current if not current.is_empty() else id)
	h.book_draft={"id":id,"batch":h.data.study.settings.batch,"goal":h.data.study.settings.goal,"difficulty":h.data.study.settings.get("difficulty","all"),"subject":subject,"page":book_page_of(h,id)}
	h.book_setup_open=true;h.rebuild()

static func close(h) -> void:
	h.book_setup_open=false;h.rebuild()

static func choose(h,key:String,value) -> void:
	h.book_draft[key]=value;h.rebuild()

static func pick_subject(h,subject:String) -> void:
	h.book_draft["subject"]=subject;h.book_draft["page"]=0
	var books=subject_books(h,subject)
	if not books.is_empty():h.book_draft["id"]=str(books[0].id)
	h.rebuild()

static func turn_page(h,delta:int) -> void:
	var subject=str(h.book_draft.get("subject","english"))
	var page=clampi(int(h.book_draft.get("page",0))+delta,0,page_count(h,subject)-1)
	h.book_draft["page"]=page
	var rows=page_books(h,subject,page)
	if not rows.is_empty():
		var found=false
		for book in rows:
			if book.id==h.book_draft.get("id",""):found=true
		if not found:h.book_draft["id"]=str(rows[0].id)
	h.rebuild()

static func card_rect(index:int,total:int) -> Rect2:
	var step=1216.0/total
	return Rect2(CARD_ORIGIN+Vector2(index*step,0),Vector2(step-12,252))

static func build(h) -> void:
	h.button("返回今日计划",Rect2(1024,80,224,36),func():close(h)).add_theme_font_size_override("font_size",15)
	h.button("自定义词书",Rect2(826,80,182,36),func():h.custom_book_ui.open(h),false,not h.state().is_empty() and h.state().get("outcome")==null).name="EditCustomBook"
	if h.book_draft.get("id","")=="custom" and str(h.book_draft.get("subject",""))!="other":
		h.book_draft["subject"]="other";h.book_draft["page"]=0
	var subject=str(h.book_draft.get("subject","english"))
	for i in SUBJECTS.size():
		var key=SUBJECTS[i][0]
		var b=h.button(SUBJECTS[i][1],Rect2(560+i*65,80,63,36),func():pick_subject(h,key),subject==key)
		b.name="Subject_"+key;b.add_theme_font_size_override("font_size",15)
	var pages=page_count(h,subject)
	var page=clampi(int(h.book_draft.get("page",0)),0,pages-1)
	h.book_draft["page"]=page
	var prev=h.button("‹",Rect2(560,118,32,30),func():turn_page(h,-1),false,page<=0)
	prev.name="BookPagePrev";prev.add_theme_font_size_override("font_size",17)
	var next=h.button("›",Rect2(784,118,32,30),func():turn_page(h,1),false,page>=pages-1)
	next.name="BookPageNext";next.add_theme_font_size_override("font_size",17)
	var books=page_books(h,subject,page)
	for i in books.size():
		var book:Dictionary=books[i]
		var selected=h.book_draft.id==book.id
		var b=h.button("",card_rect(i,PAGE_SIZE),func():choose(h,"id",book.id))
		b.name="Book_"+book.id;b.tooltip_text=str(book.name)
		b.add_theme_stylebox_override("normal",T.style(Color.TRANSPARENT,T.GREEN if selected else T.EDGE,2 if selected else 1))
		b.add_theme_stylebox_override("hover",T.style(Color(T.GREEN,0.06),T.GREEN,2))
	for i in CUSTOM.LEVELS.size():
		var level=CUSTOM.LEVELS[i]
		var b=h.button(CUSTOM.LEVEL_LABELS[i],Rect2(262+i*176,426,164,38),func():choose(h,"difficulty",level),h.book_draft.difficulty==level)
		b.name="Difficulty_"+level
		b.add_theme_font_size_override("font_size",16)
	for i in 3:
		var amount=[5,10,15][i]
		var b=h.button("%d 词" % amount,Rect2(48+i*112,529,100,42),func():choose(h,"batch",amount),h.book_draft.batch==amount)
		b.name="Batch_"+str(amount);b.add_theme_font_size_override("font_size",17)
	for i in 4:
		var amount=[5,10,20,30][i]
		var b=h.button("%d 词" % amount,Rect2(452+i*100,529,90,42),func():choose(h,"goal",amount),h.book_draft.goal==amount)
		b.name="Goal_"+str(amount);b.add_theme_font_size_override("font_size",17)
	var save=h.button("保存词书与计划",Rect2(920,529,304,42),func():h.bridge.request("book_plan_save",h.book_draft.duplicate()),true)
	save.name="SaveBookPlan";save.add_theme_font_size_override("font_size",19)

static func draw(h) -> void:
	h.text_at("选择词书",32,113,30,T.TEXT)
	h.text_at("选定一本词书，把学习变成每天的行动。",222,111,14,T.MUTED)
	var subject=str(h.book_draft.get("subject","english"))
	var pages=page_count(h,subject)
	var page=clampi(int(h.book_draft.get("page",0)),0,pages-1)
	var books=page_books(h,subject,page)
	if books.is_empty():
		h.panel(Rect2(CARD_ORIGIN,Vector2(1216,252)),T.SURFACE,T.EDGE)
		h.text_at("暂无%s词书" % SUBJECT_LABELS.get(subject,"其他"),CARD_ORIGIN.x+32,CARD_ORIGIN.y+106,22,T.TEXT)
		h.text_at("可点击右上角「自定义词书」导入本地 TXT / CSV / TSV / JSON 词表。",CARD_ORIGIN.x+32,CARD_ORIGIN.y+144,14,T.MUTED)
	for i in books.size():
		var book:Dictionary=books[i]
		var selected=h.book_draft.id==book.id
		var r=card_rect(i,PAGE_SIZE)
		var x=r.position.x;var y=r.position.y
		var book_subj=book_subject(book)
		var english=book_subj=="english"
		h.draw_rect(r,T.SURFACE)
		h.draw_rect(Rect2(x,y,5,r.size.y),T.GREEN if selected else T.EDGE)
		var code=CODES.get(book.id,SUBJECT_LABELS.get(book_subj,"词书"))
		var part=book_part(str(book.id))
		if not part.is_empty() and not english:code=code+" · "+part
		h.text_at(code,x+13,y+31,14,T.GREEN if selected else T.MUTED,-1,true)
		var title=TITLES.get(book.id,short_book_label(book)) if english else short_book_label(book)
		h.text_at(title,x+13,y+66,20 if english else 19,T.TEXT,r.size.x-24)
		h.text_at("%d" % CUSTOM.count(book,h.book_draft.difficulty),x+13,y+108,32,T.GREEN if selected else T.TEXT,-1,true)
		h.text_at("当前范围",x+107,y+105,13,T.MUTED)
		var note=NOTES.get(book.id,str(book.name)) if english else str(book.name)
		h.text_at(note,x+13,y+139,12,T.MUTED,r.size.x-23)
		h.draw_line(Vector2(x+13,y+153),Vector2(r.end.x-13,y+153),T.EDGE)
		h.text_at("已学 %d  /  到期 %d" % [book.seen,book.get("due",0)],x+13,y+179,13,T.MUTED,r.size.x-23)
		h.bar(Rect2(x+13,y+192,r.size.x-26,4),book.seen,book.count,T.GREEN)
		var sample:PackedStringArray=[]
		for j in mini(3,book.preview.size()):sample.append(book.preview[j].word)
		h.text_at(" · ".join(sample),x+13,y+224,12,T.MUTED,r.size.x-23,true)
	h.text_at("第 %d / %d 页 · 共 %d 本" % [page+1,pages,subject_books(h,subject).size()],600,140,13,T.MUTED,176)
	h.text_at("词汇难度",48,452,18,T.TEXT)
	h.text_at("基础词按常用词频前 2000 名筛选",804,452,13,T.MUTED)
	h.panel(Rect2(32,485,1216,117),T.SURFACE)
	h.text_at("每轮词数",48,516,18,T.TEXT)
	h.text_at("每日总目标",452,516,18,T.TEXT)
	var name=h.book_draft.id
	for book in h.data.books:
		if book.id==h.book_draft.id:name=book.name;break
	h.text_at(name,920,516,18,T.GREEN,304)
	h.text_at("到期复习优先，之后再补新词。",48,590,12,T.MUTED)
