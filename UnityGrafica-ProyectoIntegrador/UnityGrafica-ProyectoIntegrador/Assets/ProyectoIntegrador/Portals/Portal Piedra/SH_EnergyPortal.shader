// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "SH_EnergyPortal"
{
	Properties
	{
		[Header(Energia)]_EnergyColor("EnergyColor", Color) = (0.2071467,0.7101897,0.8962264,0)
		_EnergyIntensity("EnergyIntensity", Float) = 0
		_EnergyTexture("EnergyTexture", 2D) = "white" {}
		_EnergyDetailIntensity("EnergyDetailIntensity", Float) = 1
		_Vector0("Vector 0", Vector) = (0.5,0.5,0,0)
		[Header(Espiral)]_SpiralArms("SpiralArms", Float) = 0
		_SpiralTwist("SpiralTwist", Float) = 0
		_SpiralSpeed("SpiralSpeed", Float) = 0
		[Header(Ruido)]_NoiseScale("NoiseScale", Float) = 0
		_NoiseSpeed("NoiseSpeed", Float) = 0
		_NoiseStrength("NoiseStrength", Float) = 0
		[Header(Flow)]_FlowSpeed("FlowSpeed", Float) = 0.4
		_FlowMap("FlowMap", 2D) = "white" {}
		_FlowStrength("FlowStrength", Float) = 0
		[Header(Deformacion de la superficie del portal)]_VertexFrequency("VertexFrequency", Float) = 8
		_VertexAmplitude("VertexAmplitude", Float) = 0
		_VertexSpeed("VertexSpeed", Float) = 0
		[HideInInspector] _texcoord( "", 2D ) = "white" {}

	}
	
	SubShader
	{
		
		
		Tags { "RenderType"="Opaque" }
	LOD 100

		CGINCLUDE
		#pragma target 3.0
		ENDCG
		Blend Off
		AlphaToMask Off
		Cull Off
		ColorMask RGBA
		ZWrite On
		ZTest LEqual
		
		
		
		Pass
		{
			Name "Unlit"
			Tags { "LightMode"="ForwardBase" }
			CGPROGRAM

			

			#ifndef UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX
			//only defining to not throw compilation error over Unity 5.5
			#define UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input)
			#endif
			#pragma vertex vert
			#pragma fragment frag
			#pragma multi_compile_instancing
			#include "UnityCG.cginc"
			#include "UnityShaderVariables.cginc"


			struct appdata
			{
				float4 vertex : POSITION;
				float4 color : COLOR;
				float4 ase_texcoord : TEXCOORD0;
				float3 ase_normal : NORMAL;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};
			
			struct v2f
			{
				float4 vertex : SV_POSITION;
				#ifdef ASE_NEEDS_FRAG_WORLD_POSITION
				float3 worldPos : TEXCOORD0;
				#endif
				float4 ase_texcoord1 : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			uniform float2 _Vector0;
			uniform float _VertexFrequency;
			uniform float _VertexSpeed;
			uniform float _VertexAmplitude;
			uniform float4 _EnergyColor;
			uniform float _EnergyIntensity;
			uniform float _SpiralArms;
			uniform float _SpiralTwist;
			uniform float _SpiralSpeed;
			uniform float _NoiseSpeed;
			uniform float _NoiseScale;
			uniform float _NoiseStrength;
			uniform sampler2D _EnergyTexture;
			uniform sampler2D _FlowMap;
			uniform float4 _FlowMap_ST;
			uniform float _FlowStrength;
			uniform float _FlowSpeed;
			uniform float _EnergyDetailIntensity;
			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}
			

			
			v2f vert ( appdata v )
			{
				v2f o;
				UNITY_SETUP_INSTANCE_ID(v);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
				UNITY_TRANSFER_INSTANCE_ID(v, o);

				float2 texCoord7 = v.ase_texcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float2 CenteredUV10 = ( texCoord7 - _Vector0 );
				float RadialDistance13 = length( CenteredUV10 );
				float VertexWave122 = ( sin( ( ( RadialDistance13 * _VertexFrequency ) + ( _Time.y * _VertexSpeed ) ) ) * _VertexAmplitude );
				
				o.ase_texcoord1.xy = v.ase_texcoord.xy;
				
				//setting value to unused interpolator channels and avoid initialization warnings
				o.ase_texcoord1.zw = 0;
				float3 vertexValue = float3(0, 0, 0);
				#if ASE_ABSOLUTE_VERTEX_POS
				vertexValue = v.vertex.xyz;
				#endif
				vertexValue = ( VertexWave122 * v.ase_normal );
				#if ASE_ABSOLUTE_VERTEX_POS
				v.vertex.xyz = vertexValue;
				#else
				v.vertex.xyz += vertexValue;
				#endif
				o.vertex = UnityObjectToClipPos(v.vertex);

				#ifdef ASE_NEEDS_FRAG_WORLD_POSITION
				o.worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
				#endif
				return o;
			}
			
			fixed4 frag (v2f i ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(i);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
				fixed4 finalColor;
				#ifdef ASE_NEEDS_FRAG_WORLD_POSITION
				float3 WorldPosition = i.worldPos;
				#endif
				float2 texCoord7 = i.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
				float2 CenteredUV10 = ( texCoord7 - _Vector0 );
				float RadialAngle20 = ( ( atan2( (CenteredUV10).y , (CenteredUV10).x ) / 6.28 ) + 0.5 );
				float RadialDistance13 = length( CenteredUV10 );
				float2 texCoord51 = i.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
				float2 panner53 = ( 1.0 * _Time.y * ( float2( 0.3,1 ) * _NoiseSpeed ) + ( texCoord51 * _NoiseScale ));
				float simplePerlin2D56 = snoise( panner53 );
				simplePerlin2D56 = simplePerlin2D56*0.5 + 0.5;
				float SpiralDistortion58 = ( simplePerlin2D56 * _NoiseStrength );
				float SpiralMask44 = (0.0 + (sin( ( ( ( ( ( RadialAngle20 * _SpiralArms ) + ( RadialDistance13 * _SpiralTwist ) ) + ( _Time.y * _SpiralSpeed ) ) + SpiralDistortion58 ) * 6.28 ) ) - -1.0) * (1.0 - 0.0) / (1.0 - -1.0));
				float2 texCoord81 = i.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
				float2 uv_FlowMap = i.ase_texcoord1.xy * _FlowMap_ST.xy + _FlowMap_ST.zw;
				float2 FlowDirection71 = ( ( ( (tex2D( _FlowMap, uv_FlowMap )).rg * float2( 2,0 ) ) - float2( 1,0 ) ) * _FlowStrength );
				float temp_output_77_0 = frac( ( _Time.y * _FlowSpeed ) );
				float FlowPhaseA78 = temp_output_77_0;
				float2 FlowUVA89 = ( texCoord81 - ( FlowDirection71 * FlowPhaseA78 ) );
				float FlowPhaseB79 = frac( ( temp_output_77_0 + 0.5 ) );
				float2 FlowUVB90 = ( texCoord81 - ( FlowDirection71 * FlowPhaseB79 ) );
				float FlowBlend98 = abs( ( ( FlowPhaseA78 * 2.0 ) - 1.0 ) );
				float lerpResult101 = lerp( tex2D( _EnergyTexture, FlowUVA89 ).r , tex2D( _EnergyTexture, FlowUVB90 ).r , FlowBlend98);
				float FlowEnergyMask102 = lerpResult101;
				float EnergyDetailMask107 = ( FlowEnergyMask102 * _EnergyDetailIntensity );
				
				
				finalColor = ( ( _EnergyColor * _EnergyIntensity ) * ( SpiralMask44 + EnergyDetailMask107 ) );
				return finalColor;
			}
			ENDCG
		}
	}
	CustomEditor "ASEMaterialInspector"
	
	
}
/*ASEBEGIN
Version=18900
442;73;975;473;-1046.608;254.7827;2.101358;False;False
Node;AmplifyShaderEditor.TextureCoordinatesNode;7;-1549.493,-672.9486;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;80;-601.1198,-600.602;Inherit;False;970.5184;379.891;fases temporales del flow map;8;73;64;74;77;78;76;75;79;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;72;-637.5428,-960.3588;Inherit;False;1236.386;293.5729;decodificación del campo de direcciones del Flow Map;7;66;67;68;69;70;71;63;;1,1,1,1;0;0
Node;AmplifyShaderEditor.Vector2Node;8;-1526.815,-550.0447;Inherit;False;Property;_Vector0;Vector 0;4;0;Create;True;0;0;0;False;0;False;0.5,0.5;0.5,0.5;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.RangedFloatNode;64;-545.7204,-371.0863;Inherit;False;Property;_FlowSpeed;FlowSpeed;11;0;Create;True;0;0;0;False;2;Header(Flow);;False;0.4;0.4;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleTimeNode;73;-551.1195,-448.2404;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;66;-587.5423,-910.3583;Inherit;True;Property;_FlowMap;FlowMap;12;0;Create;True;0;0;0;False;0;False;-1;None;bc8819a71f0ce2549860476950cccd6f;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleSubtractOpNode;9;-1292.463,-589.2037;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;10;-1094.535,-578.0386;Inherit;False;CenteredUV;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;74;-364.6959,-436.054;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ComponentMaskNode;67;-263.914,-901.5618;Inherit;False;True;True;False;False;1;0;COLOR;0,0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;24;-1941.412,-117.2432;Inherit;False;1328.128;224.6556;conversion a coordenadas polares basadas en distancia y ángulo respecto del centro;7;20;16;14;15;17;21;22;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;14;-1927.04,-20.35321;Inherit;False;10;CenteredUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.FractNode;77;-244.61,-425.1277;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;68;-61.53161,-879.2341;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;2,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;16;-1673.09,28.13634;Inherit;False;False;True;False;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;76;-99.00089,-355.7105;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;63;56.17294,-782.7858;Inherit;False;Property;_FlowStrength;FlowStrength;13;0;Create;True;0;0;0;False;0;False;0;0.05;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ComponentMaskNode;15;-1674.192,-50.71;Inherit;False;True;False;False;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;69;69.4686,-881.2341;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;1,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;22;-1314.51,-63.26827;Inherit;False;178.4277;148.332;divido por 2pi;1;18;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;23;-1614.358,-388.9343;Inherit;False;710.9061;151.955;distancia al centro;3;11;12;13;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;59;-1996.013,928.4402;Inherit;False;1264.313;479.4076;ruido animado para distorsionar la energía;11;58;50;57;56;53;49;52;54;48;55;51;;1,1,1,1;0;0
Node;AmplifyShaderEditor.ATan2OpNode;17;-1429.009,-25.20812;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;70;252.8442,-876.0378;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.FractNode;75;32.59833,-343.2104;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.Vector2Node;54;-1898.636,1188.028;Inherit;False;Constant;_Vector1;Vector 1;9;0;Create;True;0;0;0;False;0;False;0.3,1;0,0;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.CommentaryNode;21;-1116.698,-67.24319;Inherit;False;249.3096;157.2607;para convertir -pi,pi a rango 0,1;1;19;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;11;-1564.358,-338.9343;Inherit;False;10;CenteredUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;18;-1264.51,-13.26838;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;6.28;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;51;-1949.965,978.4407;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;78;-90.61709,-550.6016;Inherit;False;FlowPhaseA;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;71;374.8439,-875.0378;Inherit;False;FlowDirection;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;79;145.3992,-346.9102;Inherit;False;FlowPhaseB;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;49;-1910.251,1319.513;Inherit;False;Property;_NoiseSpeed;NoiseSpeed;9;0;Create;True;0;0;0;False;0;False;0;0.3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;48;-1897.93,1102.023;Inherit;False;Property;_NoiseScale;NoiseScale;8;0;Create;True;0;0;0;False;1;Header(Ruido);False;0;6;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;99;-280.063,311.8552;Inherit;False;827.6208;147.9248;mezcla de ondas;5;98;97;96;95;94;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;94;-230.063,361.8552;Inherit;False;78;FlowPhaseA;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.LengthOpNode;12;-1334.956,-336.9342;Inherit;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;55;-1713.938,992.4015;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;19;-1070.627,-19.86243;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;82;-510.9399,115.4246;Inherit;False;71;FlowDirection;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;84;-511.4112,206.3131;Inherit;False;79;FlowPhaseB;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;83;-517.8726,-147.1738;Inherit;False;78;FlowPhaseA;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;52;-1721.375,1188.907;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;45;-1997.809,377.9324;Inherit;False;1668.355;516.6479;espiral;17;44;43;42;41;60;61;40;39;36;32;37;35;38;31;33;30;34;;1,1,1,1;0;0
Node;AmplifyShaderEditor.PannerNode;53;-1477.519,1071.405;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0,0;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;81;-244.7917,-8.814068;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;85;-280.2815,-132.7307;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;20;-838.0394,-17.37128;Inherit;False;RadialAngle;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;13;-1125.656,-329.6341;Inherit;False;RadialDistance;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;95;-34.02651,363.405;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;86;-277.1323,175.5989;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;34;-1962.439,685.1994;Inherit;False;Property;_SpiralTwist;SpiralTwist;6;0;Create;True;0;0;0;False;0;False;0;5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;87;11.33436,-157.3014;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;33;-1980.401,603.657;Inherit;False;13;RadialDistance;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;31;-1962.44,503.533;Inherit;False;Property;_SpiralArms;SpiralArms;5;0;Create;True;0;0;0;False;1;Header(Espiral);False;0;4;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;56;-1284.958,1066.65;Inherit;False;Simplex2D;True;False;2;0;FLOAT2;0,0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;88;23.63559,149.2198;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;50;-1290.23,1176.403;Inherit;False;Property;_NoiseStrength;NoiseStrength;10;0;Create;True;0;0;0;False;0;False;0;0.2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;96;105.5577,367.78;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;30;-1963.56,427.9324;Inherit;False;20;RadialAngle;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;97;236.5576,372.78;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;32;-1766.149,441.9517;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleTimeNode;37;-1762.67,720.2349;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;38;-1757.704,814.1657;Inherit;False;Property;_SpiralSpeed;SpiralSpeed;7;0;Create;True;0;0;0;False;0;False;0;0.5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;57;-1071.113,1078.682;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;89;159.9078,-152.9314;Inherit;False;FlowUVA;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;103;-270.3385,544.1467;Inherit;False;1040.348;535.1773;mezcla de fases para generar un flujo continuo;7;102;100;101;92;93;62;91;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;90;186.7415,150.5616;Inherit;False;FlowUVB;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;35;-1763.583,610.7887;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;91;-204.5947,594.1467;Inherit;False;89;FlowUVA;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;98;357.5578,374.7801;Inherit;False;FlowBlend;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;58;-927.0806,1078.333;Inherit;False;SpiralDistortion;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;36;-1578.839,508.1534;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;39;-1574.228,703.762;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;92;-220.3383,765.7502;Inherit;False;90;FlowUVB;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;100;143.205,998.3246;Inherit;False;98;FlowBlend;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;93;25.47944,801.7043;Inherit;True;Property;_TextureSample0;Texture Sample 0;2;0;Create;True;0;0;0;False;0;False;-1;None;20073046ead36444d8a6433d846d9054;True;0;False;white;Auto;False;Instance;62;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SamplerNode;62;38.70634,606.6966;Inherit;True;Property;_EnergyTexture;EnergyTexture;2;0;Create;True;0;0;0;False;0;False;-1;None;20073046ead36444d8a6433d846d9054;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;40;-1421.101,514.4598;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;61;-1404.387,635.2879;Inherit;False;58;SpiralDistortion;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;123;881.4481,617.0553;Inherit;False;1168.762;433.3582;para deformar la superficie del portal;11;115;112;116;117;114;118;119;120;121;113;122;;1,1,1,1;0;0
Node;AmplifyShaderEditor.LerpOp;101;391.879,756.3416;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;60;-1173.055,532.2454;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;112;931.4481,737.8875;Inherit;False;Property;_VertexFrequency;VertexFrequency;14;1;[Header];Create;True;1;Deformacion de la superficie del portal;0;0;False;0;False;8;8;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;114;941.6159,934.4135;Inherit;False;Property;_VertexSpeed;VertexSpeed;16;0;Create;True;0;0;0;False;0;False;0;2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleTimeNode;117;934.6469,850.8265;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;115;940.4547,667.0553;Inherit;False;13;RadialDistance;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;118;1146.941,898.7034;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;41;-1005.312,520.739;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;6.28;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;116;1172.119,682.5205;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;102;575.0089,748.9598;Inherit;False;FlowEnergyMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;105;-216.655,1155.55;Inherit;False;102;FlowEnergyMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;42;-859.8248,527.0103;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;65;-236.0324,1239.565;Inherit;False;Property;_EnergyDetailIntensity;EnergyDetailIntensity;3;0;Create;True;0;0;0;False;0;False;1;0.3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;119;1369.801,776.5876;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;106;28.19428,1203.108;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;109;1217.394,-449.6374;Inherit;False;911.1456;787.1859;PRINCIPAL;9;125;124;126;2;47;111;110;108;6;;1,1,1,1;0;0
Node;AmplifyShaderEditor.TFHCRemapNode;43;-732.7896,529.2391;Inherit;False;5;0;FLOAT;0;False;1;FLOAT;-1;False;2;FLOAT;1;False;3;FLOAT;0;False;4;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;120;1496.497,782.694;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;113;1421.139,873.5566;Inherit;False;Property;_VertexAmplitude;VertexAmplitude;15;0;Create;True;0;0;0;False;0;False;0;0.08;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;121;1644.562,825.4341;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;107;163.8629,1210.248;Inherit;False;EnergyDetailMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;44;-537.11,532.8421;Inherit;False;SpiralMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;6;1267.394,-399.6374;Inherit;False;378.1087;293.7056;color base de la energía;3;5;4;3;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;108;1301.365,-91.48457;Inherit;False;44;SpiralMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;110;1298.611,-3.477884;Inherit;False;107;EnergyDetailMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;4;1284.061,-181.3071;Inherit;False;Property;_EnergyIntensity;EnergyIntensity;1;0;Create;True;0;0;0;False;0;False;0;1.5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;3;1285.519,-349.6378;Inherit;False;Property;_EnergyColor;EnergyColor;0;0;Create;True;0;0;0;False;1;Header(Energia);False;0.2071467,0.7101897,0.8962264,0;0.2071466,0.7101897,0.8962264,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;122;1826.21,852.91;Inherit;False;VertexWave;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;5;1522.045,-294.3953;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleAddOpNode;111;1546.611,-54.47798;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;29;-1566.093,134.9779;Inherit;False;626.7616;220.1353;vector2, x es el ángulo, y es la distancia (coordenadas polares);4;26;28;25;27;;1,1,1,1;0;0
Node;AmplifyShaderEditor.NormalVertexDataNode;125;1394.795,184.4759;Inherit;False;0;5;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;124;1391.513,97.86434;Inherit;False;122;VertexWave;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;28;-1127.331,213.2186;Inherit;False;PolarUV;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.DynamicAppendNode;27;-1261.582,196.8836;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;25;-1506.646,184.9779;Inherit;False;20;RadialAngle;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;47;1723.734,-236.5876;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;26;-1516.093,279.1131;Inherit;False;13;RadialDistance;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;126;1727.203,-34.36473;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;2;1917.09,-245.5714;Float;False;True;-1;2;ASEMaterialInspector;100;1;SH_EnergyPortal;0770190933193b94aaa3065e307002fa;True;Unlit;0;0;Unlit;2;False;True;0;1;False;-1;0;False;-1;0;1;False;-1;0;False;-1;True;0;False;-1;0;False;-1;False;False;False;False;False;False;False;False;False;True;0;False;-1;True;True;2;False;-1;False;True;True;True;True;True;0;False;-1;False;False;False;False;False;False;False;True;False;255;False;-1;255;False;-1;255;False;-1;7;False;-1;1;False;-1;1;False;-1;1;False;-1;7;False;-1;1;False;-1;1;False;-1;1;False;-1;True;True;1;False;-1;True;3;False;-1;True;False;0;False;-1;0;False;-1;True;1;RenderType=Opaque=RenderType;True;2;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;1;LightMode=ForwardBase;False;0;;0;0;Standard;1;Vertex Position,InvertActionOnDeselection;1;0;1;True;False;;False;0
WireConnection;9;0;7;0
WireConnection;9;1;8;0
WireConnection;10;0;9;0
WireConnection;74;0;73;0
WireConnection;74;1;64;0
WireConnection;67;0;66;0
WireConnection;77;0;74;0
WireConnection;68;0;67;0
WireConnection;16;0;14;0
WireConnection;76;0;77;0
WireConnection;15;0;14;0
WireConnection;69;0;68;0
WireConnection;17;0;16;0
WireConnection;17;1;15;0
WireConnection;70;0;69;0
WireConnection;70;1;63;0
WireConnection;75;0;76;0
WireConnection;18;0;17;0
WireConnection;78;0;77;0
WireConnection;71;0;70;0
WireConnection;79;0;75;0
WireConnection;12;0;11;0
WireConnection;55;0;51;0
WireConnection;55;1;48;0
WireConnection;19;0;18;0
WireConnection;52;0;54;0
WireConnection;52;1;49;0
WireConnection;53;0;55;0
WireConnection;53;2;52;0
WireConnection;85;0;82;0
WireConnection;85;1;83;0
WireConnection;20;0;19;0
WireConnection;13;0;12;0
WireConnection;95;0;94;0
WireConnection;86;0;82;0
WireConnection;86;1;84;0
WireConnection;87;0;81;0
WireConnection;87;1;85;0
WireConnection;56;0;53;0
WireConnection;88;0;81;0
WireConnection;88;1;86;0
WireConnection;96;0;95;0
WireConnection;97;0;96;0
WireConnection;32;0;30;0
WireConnection;32;1;31;0
WireConnection;57;0;56;0
WireConnection;57;1;50;0
WireConnection;89;0;87;0
WireConnection;90;0;88;0
WireConnection;35;0;33;0
WireConnection;35;1;34;0
WireConnection;98;0;97;0
WireConnection;58;0;57;0
WireConnection;36;0;32;0
WireConnection;36;1;35;0
WireConnection;39;0;37;0
WireConnection;39;1;38;0
WireConnection;93;1;92;0
WireConnection;62;1;91;0
WireConnection;40;0;36;0
WireConnection;40;1;39;0
WireConnection;101;0;62;1
WireConnection;101;1;93;1
WireConnection;101;2;100;0
WireConnection;60;0;40;0
WireConnection;60;1;61;0
WireConnection;118;0;117;0
WireConnection;118;1;114;0
WireConnection;41;0;60;0
WireConnection;116;0;115;0
WireConnection;116;1;112;0
WireConnection;102;0;101;0
WireConnection;42;0;41;0
WireConnection;119;0;116;0
WireConnection;119;1;118;0
WireConnection;106;0;105;0
WireConnection;106;1;65;0
WireConnection;43;0;42;0
WireConnection;120;0;119;0
WireConnection;121;0;120;0
WireConnection;121;1;113;0
WireConnection;107;0;106;0
WireConnection;44;0;43;0
WireConnection;122;0;121;0
WireConnection;5;0;3;0
WireConnection;5;1;4;0
WireConnection;111;0;108;0
WireConnection;111;1;110;0
WireConnection;28;0;27;0
WireConnection;27;0;25;0
WireConnection;27;1;26;0
WireConnection;47;0;5;0
WireConnection;47;1;111;0
WireConnection;126;0;124;0
WireConnection;126;1;125;0
WireConnection;2;0;47;0
WireConnection;2;1;126;0
ASEEND*/
//CHKSM=98E29268FCD862CA8CD27710AC3C9D3512A6F493