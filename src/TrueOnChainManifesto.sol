// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import "openzeppelin-contracts/contracts/utils/Base64.sol";
import "openzeppelin-contracts/contracts/utils/Strings.sol";

contract TrueOnChainManifesto is ERC721 {
    using Strings for uint256;

    uint256 private _nextTokenId;
    mapping(uint256 => bytes32) public tokenSeeds;

    constructor() ERC721("True On-Chain Manifesto", "ONCHAIN") {}

    function mint() external {
        uint256 tokenId = _nextTokenId++;
        tokenSeeds[tokenId] = keccak256(abi.encodePacked(tokenId, msg.sender, block.timestamp, block.prevrandao));
        _safeMint(msg.sender, tokenId);
    }

    function _generateSVG(bytes32 seed) internal pure returns (string memory) {
        string memory hexSeed = Strings.toHexString(uint256(seed), 32);
        string memory y1 = uint256(300 + (uint8(seed[0]) % 200)).toString();
        string memory y2 = uint256(300 + (uint8(seed[1]) % 200)).toString();
        string memory y3 = uint256(300 + (uint8(seed[2]) % 200)).toString();
        string memory y4 = uint256(300 + (uint8(seed[3]) % 200)).toString();
        string memory ns = string(abi.encodePacked("http://", "www.w3.org/2000/svg"));

        return string(abi.encodePacked(
            '<svg xmlns="', ns, '" viewBox="0 0 800 800">',
            '<rect width="800" height="800" fill="#13181e"/>',
            '<path d="M 0 400 Q 150 ', y1, ', 300 400 T 550 ', y2, ' T 700 ', y3, ' T 800 ', y4, '" fill="none" stroke="#2dd4bf" stroke-opacity="0.45" stroke-width="3"/>',
            '<g stroke="#334155" stroke-width="1" fill="none">',
            '<rect x="40" y="120" width="720" height="560"/>',
            '<line x1="280" y1="120" x2="280" y2="680"/><line x1="520" y1="120" x2="520" y2="680"/>',
            '<line x1="40" y1="220" x2="760" y2="220"/><line x1="40" y1="370" x2="760" y2="370"/><line x1="40" y1="520" x2="760" y2="520"/>',
            '</g>',
            '<g font-family="sans-serif" text-anchor="middle">',
            '<text x="400" y="55" fill="#2dd4bf" font-size="24" font-weight="bold">NFT STORAGE ARCHITECTURE:</text>',
            '<text x="400" y="88" fill="#ffffff" font-size="20" font-weight="bold">THE REALITY BEHIND THE BUZZWORDS</text>',
            '<text x="160" y="160" fill="#2dd4bf" font-size="15" font-weight="bold">DECENTRALIZED (Off-Chain)</text>',
            '<text x="160" y="185" fill="#94a3b8" font-size="13">IPFS / Arweave / Irys</text>',
            '<text x="400" y="160" fill="#38bdf8" font-size="15" font-weight="bold">HYBRID ON-CHAIN</text>',
            '<text x="400" y="185" fill="#94a3b8" font-size="13">JSON + External Visuals</text>',
            '<text x="640" y="160" fill="#34d399" font-size="15" font-weight="bold">100% FULLY ON-CHAIN</text>',
            '<text x="640" y="185" fill="#94a3b8" font-size="13">Pure Solidity + HTML5</text>',
            '<text x="160" y="300" fill="#e2e8f0" font-size="15">External Nodes</text>',
            '<text x="400" y="300" fill="#e2e8f0" font-size="15">External Nodes</text>',
            '<text x="640" y="300" fill="#34d399" font-size="15" font-weight="bold">Smart Contract State</text>',
            '<text x="160" y="450" fill="#e2e8f0" font-size="15">High Dependencies</text>',
            '<text x="400" y="450" fill="#e2e8f0" font-size="15">Medium Dependencies</text>',
            '<text x="640" y="450" fill="#34d399" font-size="15" font-weight="bold">ZERO - 100% Self-Contained</text>',
            '<text x="160" y="600" fill="#e2e8f0" font-size="15">Low Autonomy</text>',
            '<text x="400" y="600" fill="#e2e8f0" font-size="15">Moderate Autonomy</text>',
            '<text x="640" y="600" fill="#34d399" font-size="15" font-weight="bold">Maximum Autonomy</text>',
            '<text x="400" y="715" fill="#64748b" font-size="11" font-family="monospace">KECCAK256: ', hexSeed, '</text>',
            '</g></svg>'
        ));
    }

    function _generateHTML(bytes32 seed) internal pure returns (string memory) {
        string memory hexSeed = Strings.toHexString(uint256(seed), 32);
        return string(abi.encodePacked(
            '<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1">',
            '<style>body{margin:0;overflow:hidden;background:#13181e;display:flex;flex-direction:column;justify-content:center;align-items:center;height:100vh;font-family:sans-serif}',
            'canvas{max-width:100%;max-height:92vh;object-fit:contain}',
            '#btn{position:fixed;bottom:14px;background:#f472b6;color:#13181e;border:none;padding:8px 24px;border-radius:20px;font-weight:bold;font-size:12px;letter-spacing:1.5px;cursor:pointer;box-shadow:0 0 15px rgba(244,114,182,0.4);transition:0.2s}',
            '#btn:hover{transform:scale(1.05)}</style></head><body>',
            '<canvas id="c"></canvas><button id="btn">CLICK</button><script>',
            'const h="', hexSeed, '",c=document.getElementById("c"),x=c.getContext("2d"),btn=document.getElementById("btn");',
            'let w=c.width=800,g=c.height=800,t=0,actx,play=false;',
            'const b=[];for(let i=2;i<h.length;i+=2)b.push(parseInt(h.substr(i,2),16));',
            'function d(){',
            'x.fillStyle="#13181e";x.fillRect(0,0,w,g);',
            'x.beginPath();x.lineWidth=3;x.strokeStyle=play?"rgba(244,114,182,0.6)":"rgba(45,212,191,0.45)";',
            'for(let i=0;i<=w;i+=10){',
            'let idx=Math.floor((i/w)*31),freq=(b[idx]/255)*0.02+0.005,amp=(b[(idx+1)%32]/255)*120+40;',
            'let y=g/2+Math.sin(i*freq+t+(b[0]/40))*amp+Math.cos(t*0.7+i*0.01)*(b[1]/3);',
            'i===0?x.moveTo(i,y):x.lineTo(i,y);}',
            'x.stroke();',
            'x.strokeStyle="#334155";x.lineWidth=1;x.strokeRect(40,120,720,560);',
            'x.beginPath();x.moveTo(280,120);x.lineTo(280,680);x.moveTo(520,120);x.lineTo(520,680);',
            'x.moveTo(40,220);x.lineTo(760,220);x.moveTo(40,370);x.lineTo(760,370);x.moveTo(40,520);x.lineTo(760,520);x.stroke();',
            'x.textAlign="center";x.fillStyle="#2dd4bf";x.font="bold 24px sans-serif";',
            'x.fillText("NFT STORAGE ARCHITECTURE:",400,55);',
            'x.fillStyle="#fff";x.font="bold 20px sans-serif";x.fillText("THE REALITY BEHIND THE BUZZWORDS",400,88);',
            'const cols=[["DECENTRALIZED (Off-Chain)","IPFS / Arweave / Irys","#2dd4bf",160],["HYBRID ON-CHAIN","JSON + External Visuals","#38bdf8",400],["100% FULLY ON-CHAIN","Pure Solidity + HTML5","#34d399",640]];',
            'cols.forEach(k=>{x.fillStyle=k[2];x.font="bold 15px sans-serif";x.fillText(k[0],k[3],160);x.fillStyle="#94a3b8";x.font="13px sans-serif";x.fillText(k[1],k[3],185);});',
            'const rows=[["External Nodes","External Nodes","Smart Contract State",300],["High Dependencies","Medium Dependencies","ZERO - 100% Self-Contained",450],["Low Autonomy","Moderate Autonomy","Maximum Autonomy",600]];',
            'rows.forEach(r=>{x.fillStyle="#e2e8f0";x.font="15px sans-serif";x.fillText(r[0],160,r[2]);x.fillText(r[1],400,r[2]);x.fillStyle="#34d399";x.font="bold 15px sans-serif";x.fillText(r[2],640,r[2]);});',
            'x.fillStyle="#64748b";x.font="11px monospace";x.fillText("KECCAK256: "+h,400,715);',
            't+=0.02;requestAnimationFrame(d);}d();',
            'btn.onclick=()=>{if(!actx){actx=new(window.AudioContext||window.webkitAudioContext)();',
            'let b0=0,b1=0,b2=0,b3=0,b4=0,b5=0,b6=0,n=actx.createScriptProcessor(4096,1,1);',
            'n.onaudioprocess=e=>{let o=e.outputBuffer.getChannelData(0);for(let i=0;i<4096;i++){let w=Math.random()*2-1;',
            'b0=0.99886*b0+w*0.0555179;b1=0.99332*b1+w*0.0750759;b2=0.969*b2+w*0.153852;b3=0.8665*b3+w*0.3104856;',
            'b4=0.55*b4+w*0.5329522;b5=-0.7616*b5-w*0.016898;o[i]=(b0+b1+b2+b3+b4+b5+b6+w*0.5362)*0.02;b6=w*0.115926;}};',
            'let f=actx.createBiquadFilter();f.type="lowpass";f.frequency.value=300+(b[0]*3);n.connect(f);f.connect(actx.destination);play=true;',
            '}else{play?actx.suspend():actx.resume();play=!play;}',
            'btn.innerText=play?"ON":"CLICK";};',
            '</script></body></html>'
        ));
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        bytes32 seed = tokenSeeds[tokenId];

        string memory imageURI = string(abi.encodePacked(
            "data:image/svg+xml;base64,",
            Base64.encode(bytes(_generateSVG(seed)))
        ));

        string memory animURI = string(abi.encodePacked(
            "data:text/html;base64,",
            Base64.encode(bytes(_generateHTML(seed)))
        ));

        string memory json = Base64.encode(bytes(string(abi.encodePacked(
            '{"name": "True On-Chain #', tokenId.toString(), '",',
            '"description": "100% Fully On-Chain HTML5, SVG & Web Audio rendered directly from Solidity with a unique keccak256 wave.",',
            '"image": "', imageURI, '",',
            '"animation_url": "', animURI, '"}'
        ))));

        return string(abi.encodePacked("data:application/json;base64,", json));
    }
}
