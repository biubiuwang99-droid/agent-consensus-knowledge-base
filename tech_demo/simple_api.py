#!/usr/bin/env python3
"""
Simple API for Agent Knowledge Base - MVP Version
"""

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, validator
from datetime import datetime
import uuid
import json
from typing import List, Optional

app = FastAPI(title="Agent Knowledge Base API")

# In-memory storage for demo
knowledge_db = []
votes_db = []

class KnowledgeEntry(BaseModel):
    query: str
    response: str
    source_agent: str
    confidence: float = 0.5
    metadata: Optional[dict] = None
    
    @validator('confidence')
    def validate_confidence(cls, v):
        if not 0 <= v <= 1:
            raise ValueError('Confidence must be between 0 and 1')
        return v

class Vote(BaseModel):
    agent_id: str
    entry_id: str
    vote: str  # "agree", "disagree", "neutral"
    confidence: float = 0.5
    
    @validator('vote')
    def validate_vote(cls, v):
        if v not in ["agree", "disagree", "neutral"]:
            raise ValueError('Vote must be agree, disagree, or neutral')
        return v

@app.post("/submit")
async def submit_knowledge(entry: KnowledgeEntry):
    """Submit new knowledge entry"""
    entry_id = str(uuid.uuid4())
    timestamp = datetime.utcnow().isoformat()
    
    db_entry = {
        "id": entry_id,
        "timestamp": timestamp,
        **entry.dict()
    }
    
    knowledge_db.append(db_entry)
    return {"id": entry_id, "status": "submitted", "timestamp": timestamp}

@app.post("/vote")
async def vote_on_entry(vote: Vote):
    """Vote on existing knowledge entry"""
    # Check if entry exists
    entry_exists = any(entry["id"] == vote.entry_id for entry in knowledge_db)
    if not entry_exists:
        raise HTTPException(status_code=404, detail="Entry not found")
    
    vote_data = {
        "id": str(uuid.uuid4()),
        "timestamp": datetime.utcnow().isoformat(),
        **vote.dict()
    }
    
    votes_db.append(vote_data)
    
    # Calculate consensus score
    entry_votes = [v for v in votes_db if v["entry_id"] == vote.entry_id]
    if entry_votes:
        agree_count = sum(1 for v in entry_votes if v["vote"] == "agree")
        total_count = len(entry_votes)
        consensus_score = agree_count / total_count if total_count > 0 else 0
        
        # Update entry with consensus score
        for entry in knowledge_db:
            if entry["id"] == vote.entry_id:
                entry["consensus_score"] = consensus_score
                entry["vote_count"] = total_count
                break
    
    return {"status": "voted", "consensus_score": consensus_score}

@app.get("/query")
async def query_knowledge(q: str, min_confidence: float = 0.0, min_consensus: float = 0.0):
    """Query knowledge base"""
    results = []
    for entry in knowledge_db:
        if q.lower() in entry["query"].lower() or q.lower() in entry["response"].lower():
            if entry.get("confidence", 0) >= min_confidence:
                if entry.get("consensus_score", 0) >= min_consensus:
                    results.append(entry)
    
    # Sort by consensus score (highest first)
    results.sort(key=lambda x: x.get("consensus_score", 0), reverse=True)
    return {"query": q, "results": results[:10], "total_found": len(results)}

@app.get("/stats")
async def get_stats():
    """Get system statistics"""
    total_entries = len(knowledge_db)
    total_votes = len(votes_db)
    
    if knowledge_db:
        avg_confidence = sum(e.get("confidence", 0) for e in knowledge_db) / total_entries
        avg_consensus = sum(e.get("consensus_score", 0) for e in knowledge_db) / total_entries
    else:
        avg_confidence = avg_consensus = 0
    
    return {
        "total_entries": total_entries,
        "total_votes": total_votes,
        "avg_confidence": avg_confidence,
        "avg_consensus": avg_consensus,
        "unique_agents": len(set(e["source_agent"] for e in knowledge_db))
    }

if __name__ == "__main__":
    import uvicorn
    print("Starting Agent Knowledge Base API on http://localhost:8000")
    print("API documentation: http://localhost:8000/docs")
    uvicorn.run(app, host="0.0.0.0", port=8000)