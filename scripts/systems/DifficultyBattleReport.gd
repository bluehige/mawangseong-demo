extends RefCounted
## Actual observed breaches only. Never reconstruct missing old battle records.
static func fresh() -> Dictionary:
	return {"throne":{},"first_down":{},"missed":{}}

static func record(report: Dictionary, kind: String, id: String, amount: int, time: float) -> void:
	if kind=="throne" and amount>0:
		report.throne[id]=int(report.throne.get(id,0))+amount
		report.missed[id]=true
	elif kind=="escaped": report.missed[id]=true
	elif kind=="down" and report.first_down.is_empty(): report.first_down={"id":id,"time":time}

static func summary(report: Dictionary) -> Dictionary:
	var causes: Array=[]
	for id in report.get("throne",{}): causes.append({"id":id,"amount":int(report.throne[id])})
	causes.sort_custom(func(a,b): return a.amount>b.amount if a.amount!=b.amount else a.id<b.id)
	var missed: Array=report.get("missed",{}).keys(); missed.sort()
	return {"causes":causes.slice(0,3),"first_down":report.get("first_down",{}).duplicate(true),"missed":missed}
