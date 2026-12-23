// render(frag, passes, post, uniforms): accumulates jittered samples of vec3 render(vec2 fragCoord) at full res
const Q=+(new URLSearchParams(location.search).get('q')||1);
const W=Math.round(3600*Q),H=Math.round(2338*Q);
function render(frag,passes,setU,grade){
 const c=document.createElement('canvas');c.width=W;c.height=H;
 const gl=c.getContext('webgl2',{preserveDrawingBuffer:true});
 gl.getExtension('EXT_color_buffer_float');gl.getExtension('EXT_float_blend');
 const V='#version 300 es\nin vec2 a;void main(){gl_Position=vec4(a,0,1);}';
 const mk=f=>{const p=gl.createProgram();for(const[t,s]of[[gl.VERTEX_SHADER,V],[gl.FRAGMENT_SHADER,f]]){const o=gl.createShader(t);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(o));gl.attachShader(p,o)}gl.bindAttribLocation(p,0,'a');gl.linkProgram(p);if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));return p};
 const head=`#version 300 es
precision highp float;precision highp int;uniform vec2 R;uniform float seed;out vec4 o;
uint st;float rnd(){st=st*747796405u+2891336453u;uint w=((st>>((st>>28u)+4u))^st)*277803737u;w=(w>>22u)^w;return float(w)/4294967296.;}
`;
 const p1=mk(head+frag+`
void main(){st=uint(gl_FragCoord.x)*1973u+uint(gl_FragCoord.y)*9277u+uint(seed)*26699u;rnd();rnd();
 vec2 j=vec2(rnd(),rnd());vec3 c=render(gl_FragCoord.xy-.5+j);if(any(isnan(c))||any(isinf(c)))c=vec3(0);o=vec4(min(c,vec3(12)),1);}`);
 const p2=mk(head+'uniform sampler2D T;'+grade+`
void main(){vec4 t=texelFetch(T,ivec2(gl_FragCoord.xy),0);st=uint(gl_FragCoord.x)*1973u+uint(gl_FragCoord.y)*9277u;rnd();rnd();
 vec3 c=grade(t.rgb/t.a,gl_FragCoord.xy/R);c+=(rnd()+rnd()-1.)/255.;o=vec4(c,1);}`);
 const b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);gl.enableVertexAttribArray(0);gl.vertexAttribPointer(0,2,gl.FLOAT,false,0,0);
 const tx=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,tx);gl.texStorage2D(gl.TEXTURE_2D,1,gl.RGBA32F,W,H);
 for(const k of[gl.TEXTURE_MIN_FILTER,gl.TEXTURE_MAG_FILTER])gl.texParameteri(gl.TEXTURE_2D,k,gl.NEAREST);
 const fb=gl.createFramebuffer();gl.bindFramebuffer(gl.FRAMEBUFFER,fb);gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,tx,0);
 gl.viewport(0,0,W,H);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);gl.useProgram(p1);
 const U=(p,n)=>gl.getUniformLocation(p,n);gl.uniform2f(U(p1,'R'),W,H);if(setU)setU(gl,n=>U(p1,n));
 gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE);gl.enable(gl.SCISSOR_TEST);
 const px=new Float32Array(4),N=6;
 for(let i=0;i<passes;i++){gl.uniform1f(U(p1,'seed'),i+1);
  const RG=new URLSearchParams(location.search).get('reg')?.split(',').map(Number),M=RG?1:window.TILES||1,NY=RG?1:M>1?M:N;for(let y=0;y<NY;y++)for(let x=0;x<M;x++){let y0=Math.floor(y*H/NY),y1=Math.floor((y+1)*H/NY),x0=Math.floor(x*W/M),x1=Math.floor((x+1)*W/M);if(RG){x0=RG[0];x1=RG[2];y0=H-RG[3];y1=H-RG[1]}gl.scissor(x0,y0,x1-x0,y1-y0);gl.drawArrays(gl.TRIANGLES,0,3);gl.readPixels(x0,y0,1,1,gl.RGBA,gl.FLOAT,px);for(let k=0;k<8&&px[3]!==i+1&&!gl.isContextLost();k++){window.RETRY=(window.RETRY||0)+1;gl.drawArrays(gl.TRIANGLES,0,3);gl.readPixels(x0,y0,1,1,gl.RGBA,gl.FLOAT,px);}if(gl.isContextLost()||px[3]!==i+1)throw Error('dropped tile pass '+i+' '+x+','+y+' a='+px[3]);}}
 {const r=new Float32Array(W*4);let bad=0;for(let y=3;y<H;y+=16){gl.readPixels(0,y,W,1,gl.RGBA,gl.FLOAT,r);for(let x=3;x<W*4;x+=4)if(r[x]!==passes)bad++;}if(bad&&!new URLSearchParams(location.search).get('reg'))throw Error('uneven samples: '+bad);}
 gl.disable(gl.SCISSOR_TEST);gl.disable(gl.BLEND);gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.useProgram(p2);gl.uniform2f(U(p2,'R'),W,H);gl.drawArrays(gl.TRIANGLES,0,3);
 if(gl.getError())throw Error('gl error');
 const d=document.createElement('canvas');d.width=W;d.height=H;const x=d.getContext('2d');x.drawImage(c,0,0);x.scale(W/1800,W/1800);return[d,x];}
function done(d){document.body.innerHTML='<pre id=out>'+(new URLSearchParams(location.search).get('j')?d.toDataURL('image/jpeg',.94):d.toDataURL('image/png'))+'</pre>'}
window.onerror=(m)=>{document.body.innerHTML='<pre>ERR '+m+'</pre>'};
