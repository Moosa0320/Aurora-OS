function numbers(value, max, count) {
    let parts=value.trim().split(/[ ,]+/)
    if (!value.trim() || parts.length>32 || (count && parts.length!==count) ||
        parts.some(x=>!/^\d+$/.test(x) || Number(x)>max)) throw Error("Enter "+(count||"1–32")+" integers from 0 to "+max)
    return parts.map(Number)
}

function cpu(policy, arrivals, lengths, priorities, quantum) {
    let left=lengths.slice(), finish=[], order=[], ready=[], clock=0, steps=[]
    if (left.includes(0)) throw Error("Burst lengths must be positive")
    for(let i=0;i<left.length;i++) order.push(i)
    order.sort((a,b)=>arrivals[a]-arrivals[b] || a-b)
    function admit() {
        while(order.length && arrivals[order[0]]<=clock) ready.push(order.shift())
    }
    while(order.length || ready.length) {
        if(!ready.length && arrivals[order[0]]>clock) {
            steps.push({job:-1,start:clock,duration:arrivals[order[0]]-clock})
            clock=arrivals[order[0]]
        }
        admit()
        if(policy===2 || policy===3) {
            let key=policy===2?lengths:priorities
            ready.sort((a,b)=>key[a]-key[b] || arrivals[a]-arrivals[b] || a-b)
        }
        let j=ready.shift(), n=policy===1?Math.min(quantum,left[j]):left[j]
        steps.push({job:j,start:clock,duration:n})
        clock+=n
        left[j]-=n
        admit()
        if(left[j]) ready.push(j)
        else finish[j]=clock
    }
    let waits=finish.map((t,i)=>t-arrivals[i]-lengths[i])
    return {steps:steps,total:clock,waits:waits,mean:waits.reduce((a,b)=>a+b,0)/left.length}
}

function pages(refs, capacity, policy) {
    let frames=[], faults=0, head=0, history=[]
    refs.forEach((p,i)=>{
        let miss=!frames.includes(p)
        if(miss) {
            faults++
            if(frames.length<capacity) frames.push(p)
            else {
                let slot=head
                if(policy===0) head=(head+1)%capacity
                else if(policy===1) {
                    let last=frames.map(x=>refs.lastIndexOf(x,i-1))
                    slot=last.indexOf(Math.min.apply(null,last))
                } else {
                    let next=frames.map(x=>refs.indexOf(x,i+1)<0?Infinity:refs.indexOf(x,i+1))
                    slot=next.indexOf(Math.max.apply(null,next))
                }
                frames[slot]=p
            }
        }
        history.push({value:p,frames:frames.slice(),miss:miss})
    })
    return {history:history,faults:faults}
}

function disk(queue,head,policy) {
    let path=[head], pending=queue.slice(), distance=0
    if(policy===0) path=path.concat(queue)
    else if(policy===1) {
        while(pending.length) {
            let last=path[path.length-1]
            pending.sort((a,b)=>Math.abs(a-last)-Math.abs(b-last))
            path.push(pending.shift())
        }
    } else {
        let above=queue.filter(x=>x>=head).sort((a,b)=>a-b)
        let below=queue.filter(x=>x<head).sort((a,b)=>a-b)
        path=path.concat(above)
        if(below.length) {
            if(path[path.length-1]!==199) path.push(199)
            if(policy===3) path.push(0)
            else below.reverse()
            path=path.concat(below)
        }
    }
    for(let i=1;i<path.length;i++) distance+=Math.abs(path[i]-path[i-1])
    return {path:path,distance:distance}
}

function banker(available,held,maximum) {
    let work=available.slice(), done=[], sequence=[]
    for(let i=0;i<held.length;i++)
        if(held[i].some((v,k)=>v>maximum[i][k])) throw Error("Allocation exceeds maximum")
    for(let pass=0;pass<held.length;pass++) {
        for(let i=0;i<held.length;i++) {
            if(!done[i] && maximum[i].every((v,k)=>v-held[i][k]<=work[k])) {
                done[i]=true
                sequence.push("P"+(i+1))
                work=work.map((v,k)=>v+held[i][k])
            }
        }
    }
    return {safe:sequence.length===held.length,sequence:sequence}
}
