# ArtQuest - Creative Journey & Artistic Milestone Smart Contract

## Overview

ArtQuest is a blockchain-based platform that gamifies the creative process by allowing artists to embark on collaborative artistic journeys, earn inspiration points, and collect milestone NFTs. The platform encourages artistic exploration across different mediums while building a community of creators.

## Key Features

### 🎨 **Artistic Journeys**
- **Quest Creation**: Admin can create themed artistic challenges with specific parameters
- **Journey Participation**: Artists can join active journeys to earn rewards
- **Medium Diversity**: Support for multiple artistic mediums with synergy bonuses
- **Limited Capacity**: Each journey has a maximum number of participating artists

### 🏆 **Milestone System**
- **NFT Milestones**: Each journey participation mints a unique creative milestone NFT
- **Progress Tracking**: Artists can view their complete milestone collection
- **Achievement History**: Permanent record of artistic accomplishments

### ✨ **Inspiration Economy**
- **Inspiration Points**: Earned through journey participation with medium-based bonuses
- **Spending Mechanism**: Artists can channel inspiration points for various activities
- **Medium Harmonies**: Bonus system based on artistic medium combinations
- **Synergy Boosts**: Additional rewards for exploring compatible mediums

## Smart Contract Architecture

### NFT Tokens
```clarity
(define-non-fungible-token creative-milestone uint)
(define-non-fungible-token inspiration-crystal uint)
```

### Core Data Structures

#### Art Journeys
```clarity
art-journeys: {
    quest-title: string (max 50 chars)
    launch-moment: block height
    max-artists: maximum participants
    current-artists: current participant count
    inspiration-value: base reward amount
    medium-tags: list of artistic mediums
}
```

#### Artist Data
```clarity
artist-milestones: {
    milestones: list of earned milestone NFT IDs
}

artist-inspiration: {
    total-inspiration: cumulative points earned
    spent-inspiration: points already used
    medium-harmonies: unique medium bonuses collected
}
```

## Core Functions

### Administrative Functions

#### `forge-medium-synergy`
Creates synergy bonuses for specific artistic mediums.
```clarity
(forge-medium-synergy medium-tag boost)
```
- **Parameters**: 
  - `medium-tag`: String identifier for the medium (max 20 chars)
  - `boost`: Synergy multiplier (1-5)
- **Access**: Contract owner only
- **Returns**: Medium tag on success

#### `create-art-journey`
Launches a new artistic journey/quest.
```clarity
(create-art-journey quest-title launch-moment max-artists inspiration-value medium-tags)
```
- **Parameters**:
  - `quest-title`: Journey name (max 50 chars)
  - `launch-moment`: Block height when journey becomes active
  - `max-artists`: Maximum participants (max 1000)
  - `inspiration-value`: Base inspiration reward (max 10000)
  - `medium-tags`: List of relevant artistic mediums (max 10)
- **Access**: Contract owner only
- **Returns**: Journey ID on success

### Artist Functions

#### `embark-on-journey`
Join an active artistic journey.
```clarity
(embark-on-journey journey-id)
```
- **Parameters**: 
  - `journey-id`: ID of the journey to join
- **Effects**:
  - Mints a creative milestone NFT
  - Awards inspiration points (base + medium bonuses)
  - Updates artist's milestone collection
  - Records medium harmonies
- **Returns**: Milestone NFT ID on success

#### `channel-inspiration`
Spend accumulated inspiration points.
```clarity
(channel-inspiration points)
```
- **Parameters**: 
  - `points`: Amount of inspiration to spend
- **Requirements**: Artist must have sufficient available inspiration
- **Returns**: Points spent on success

### Read-Only Functions

#### `get-artist-milestones`
Retrieve an artist's milestone collection.
```clarity
(get-artist-milestones artist)
```

#### `get-artist-inspiration`
Get an artist's inspiration status.
```clarity
(get-artist-inspiration artist)
```

#### `get-journey-details`
Fetch journey information.
```clarity
(get-journey-details journey-id)
```

#### `get-medium-synergy`
Check synergy bonus for a medium.
```clarity
(get-medium-synergy medium-tag)
```

## Inspiration Calculation System

The inspiration system rewards artists based on:

1. **Base Inspiration**: Set per journey by the admin
2. **Medium Synergy**: Bonus multipliers for specific artistic mediums
3. **Harmony Collection**: Artists collect unique medium bonuses over time

**Formula**: `Total Inspiration = Base × (1 + Sum of Medium Bonuses)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-PERMISSION-DENIED | Insufficient permissions for action |
| 101 | ERR-JOURNEY-COMPLETE | Journey has reached maximum capacity |
| 102 | ERR-ALREADY-EMBARKED | Artist already participating in journey |
| 103 | ERR-INSUFFICIENT-INSPIRATION | Not enough inspiration points to spend |
| 104 | ERR-INSPIRATION-GRANT-FAILED | Failed to award inspiration points |
| 105 | ERR-INVALID-JOURNEY-PARAMS | Invalid parameters for journey creation |
| 106 | ERR-MEDIUM-NOT-EXISTS | Referenced medium doesn't exist |
| 107 | ERR-INVALID-MEDIUM-TAG | Invalid medium tag format |

## Usage Examples

### 1. Setting Up Medium Synergies
```clarity
;; Create synergy for digital art
(forge-medium-synergy "digital-art" u3)

;; Create synergy for traditional painting
(forge-medium-synergy "painting" u2)

;; Create synergy for sculpture
(forge-medium-synergy "sculpture" u4)
```

### 2. Creating an Art Journey
```clarity
;; Launch a multi-medium exploration journey
(create-art-journey 
    "Digital Renaissance 2025"
    u1000000  ;; Launch at future block
    u50       ;; Max 50 artists
    u1000     ;; Base 1000 inspiration
    (list "digital-art" "painting" "mixed-media")
)
```

### 3. Artist Participation
```clarity
;; Join journey #1
(embark-on-journey u1)

;; Spend 500 inspiration points
(channel-inspiration u500)
```

## Security Features

- **Access Control**: Administrative functions restricted to contract owner
- **Input Validation**: All parameters validated against defined limits
- **Duplicate Prevention**: Artists cannot join the same journey twice
- **Resource Management**: Journey capacity limits and inspiration balance checks
