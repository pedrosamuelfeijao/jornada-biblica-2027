export function canOpen(index,finished){return Number.isInteger(index)&&index>=0&&(index===0||finished.includes(index-1))}
export function canQuiz(day,finished){return day.chapters.length>0&&day.chapters.every((_,i)=>finished.includes(i))}
export function score(plan,verified){return plan.filter(d=>verified.includes(d.date)).reduce((n,d)=>n+d.chapters.length,0)}
export function answerDemo(day,finished,question,choice,verified){if(!canQuiz(day,finished)||!Number.isInteger(choice)||choice<0||choice>3)throw Error('Leitura ou resposta inválida');return {correct:choice===question.answer,verified:choice===question.answer?[...new Set([...verified,day.date])]:verified}}
