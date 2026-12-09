// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "SH_SpacePortal"
{
	Properties
	{
		_StarfieldTexture("StarfieldTexture", 2D) = "white" {}
		_StarfieldTiling("StarfieldTiling", Float) = 0
		_NebulaTiling("NebulaTiling", Float) = 0.3
		_NebulaTexture("NebulaTexture", 2D) = "white" {}
		_NebulaIntensity("NebulaIntensity", Float) = 0.5
		_NebulaDirection("NebulaDirection", Vector) = (0.1,0.05,0,0)
		_NebulaSpeed("NebulaSpeed", Float) = 0.15
		_ParallaxStrength("ParallaxStrength", Float) = 0
		_PortalInnerRadius("PortalInnerRadius", Float) = 0.35
		_PortalOuterRadius("PortalOuterRadius", Float) = 0.35
		_NearStarsTexture("NearStarsTexture", 2D) = "white" {}
		_NearStarsTiling("NearStarsTiling", Float) = 0
		_NearStarsParallax("NearStarsParallax", Float) = 2
		_NearStarsIntensity("NearStarsIntensity", Float) = 0.8

	}
	
	SubShader
	{
		
		
		Tags { "RenderType"="Transparent"  }
	LOD 100

		CGINCLUDE
		#pragma target 3.0
		ENDCG
		Blend SrcAlpha OneMinusSrcAlpha
		AlphaToMask Off
		Cull Off
		ColorMask RGBA
		ZWrite Off
		ZTest LEqual
		Offset 0 , 0
		
		
		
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
			#define ASE_NEEDS_FRAG_WORLD_POSITION


			struct appdata
			{
				float4 vertex : POSITION;
				float4 color : COLOR;
				float4 ase_tangent : TANGENT;
				float3 ase_normal : NORMAL;
				float4 ase_texcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};
			
			struct v2f
			{
				float4 vertex : SV_POSITION;
				#ifdef ASE_NEEDS_FRAG_WORLD_POSITION
				float3 worldPos : TEXCOORD0;
				#endif
				float4 ase_texcoord1 : TEXCOORD1;
				float4 ase_texcoord2 : TEXCOORD2;
				float4 ase_texcoord3 : TEXCOORD3;
				float4 ase_texcoord4 : TEXCOORD4;
				float4 ase_texcoord5 : TEXCOORD5;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			uniform sampler2D _StarfieldTexture;
			uniform float _StarfieldTiling;
			uniform sampler2D _NebulaTexture;
			uniform float2 _NebulaDirection;
			uniform float _NebulaSpeed;
			uniform float _ParallaxStrength;
			uniform float _NebulaTiling;
			uniform float _NebulaIntensity;
			uniform sampler2D _NearStarsTexture;
			uniform float _NearStarsTiling;
			uniform float _NearStarsParallax;
			uniform float _NearStarsIntensity;
			uniform float _PortalInnerRadius;
			uniform float _PortalOuterRadius;

			
			v2f vert ( appdata v )
			{
				v2f o;
				UNITY_SETUP_INSTANCE_ID(v);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
				UNITY_TRANSFER_INSTANCE_ID(v, o);

				float4 ase_clipPos = UnityObjectToClipPos(v.vertex);
				float4 screenPos = ComputeScreenPos(ase_clipPos);
				o.ase_texcoord1 = screenPos;
				float3 ase_worldTangent = UnityObjectToWorldDir(v.ase_tangent);
				o.ase_texcoord2.xyz = ase_worldTangent;
				float3 ase_worldNormal = UnityObjectToWorldNormal(v.ase_normal);
				o.ase_texcoord3.xyz = ase_worldNormal;
				float ase_vertexTangentSign = v.ase_tangent.w * unity_WorldTransformParams.w;
				float3 ase_worldBitangent = cross( ase_worldNormal, ase_worldTangent ) * ase_vertexTangentSign;
				o.ase_texcoord4.xyz = ase_worldBitangent;
				
				o.ase_texcoord5.xy = v.ase_texcoord.xy;
				
				//setting value to unused interpolator channels and avoid initialization warnings
				o.ase_texcoord2.w = 0;
				o.ase_texcoord3.w = 0;
				o.ase_texcoord4.w = 0;
				o.ase_texcoord5.zw = 0;
				float3 vertexValue = float3(0, 0, 0);
				#if ASE_ABSOLUTE_VERTEX_POS
				vertexValue = v.vertex.xyz;
				#endif
				vertexValue = vertexValue;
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
				float4 screenPos = i.ase_texcoord1;
				float4 ase_screenPosNorm = screenPos / screenPos.w;
				ase_screenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_screenPosNorm.z : ase_screenPosNorm.z * 0.5 + 0.5;
				float2 ScreenUV7 = (ase_screenPosNorm).xy;
				float3 ase_worldTangent = i.ase_texcoord2.xyz;
				float3 ase_worldNormal = i.ase_texcoord3.xyz;
				float3 ase_worldBitangent = i.ase_texcoord4.xyz;
				float3 tanToWorld0 = float3( ase_worldTangent.x, ase_worldBitangent.x, ase_worldNormal.x );
				float3 tanToWorld1 = float3( ase_worldTangent.y, ase_worldBitangent.y, ase_worldNormal.y );
				float3 tanToWorld2 = float3( ase_worldTangent.z, ase_worldBitangent.z, ase_worldNormal.z );
				float3 ase_worldViewDir = UnityWorldSpaceViewDir(WorldPosition);
				ase_worldViewDir = normalize(ase_worldViewDir);
				float3 ase_tanViewDir =  tanToWorld0 * ase_worldViewDir.x + tanToWorld1 * ase_worldViewDir.y  + tanToWorld2 * ase_worldViewDir.z;
				ase_tanViewDir = normalize(ase_tanViewDir);
				float2 ParallaxOffset36 = ( ( (ase_tanViewDir).xy / max( (ase_tanViewDir).z , 0.1 ) ) * _ParallaxStrength );
				float3 appendResult39 = (float3(ParallaxOffset36 , 0.0));
				float3x3 ase_tangentToWorldFast = float3x3(ase_worldTangent.x,ase_worldBitangent.x,ase_worldNormal.x,ase_worldTangent.y,ase_worldBitangent.y,ase_worldNormal.y,ase_worldTangent.z,ase_worldBitangent.z,ase_worldNormal.z);
				float3 tangentToWorldDir40 = mul( ase_tangentToWorldFast, appendResult39 );
				float2 WorldUV13 = ( (WorldPosition).xy * _NebulaTiling );
				float2 panner27 = ( _Time.y * ( _NebulaDirection * _NebulaSpeed ) + ( (tangentToWorldDir40).xy + WorldUV13 ));
				float4 NebulaLayer20 = ( tex2D( _NebulaTexture, panner27 ) * _NebulaIntensity );
				float4 NearStarsLayer67 = ( tex2D( _NearStarsTexture, ( ( ScreenUV7 * _NearStarsTiling ) + ( ParallaxOffset36 * _NearStarsParallax ) ) ) * _NearStarsIntensity );
				float2 texCoord2 = i.ase_texcoord5.xy * float2( 1,1 ) + float2( 0,0 );
				float smoothstepResult50 = smoothstep( _PortalInnerRadius , _PortalOuterRadius , length( ( texCoord2 - float2( 0.5,0.5 ) ) ));
				float PortalMask52 = ( 1.0 - smoothstepResult50 );
				float4 appendResult56 = (float4((( ( tex2D( _StarfieldTexture, ( ScreenUV7 * _StarfieldTiling ) ) + NebulaLayer20 ) + NearStarsLayer67 )).rgb , PortalMask52));
				
				
				finalColor = appendResult56;
				return finalColor;
			}
			ENDCG
		}
	}
	CustomEditor "ASEMaterialInspector"
	
	
}
/*ASEBEGIN
Version=18900
442;73;975;454;-122.1447;-2.860006;1.356218;False;False
Node;AmplifyShaderEditor.CommentaryNode;37;-1781.774,693.6712;Inherit;False;1262.755;289.5421;parallax de la nebulosa;8;31;29;30;33;32;35;34;36;;1,1,1,1;0;0
Node;AmplifyShaderEditor.ViewDirInputsCoordNode;29;-1731.774,743.6712;Inherit;False;Tangent;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.ComponentMaskNode;31;-1502.703,862.2133;Inherit;False;False;False;True;False;1;0;FLOAT3;0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMaxOpNode;32;-1291.703,848.2133;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ComponentMaskNode;30;-1501.703,750.2133;Inherit;False;True;True;False;False;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;33;-1136.703,768.2133;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;34;-1134.703,866.2133;Inherit;False;Property;_ParallaxStrength;ParallaxStrength;7;0;Create;True;0;0;0;False;0;False;0;0.05;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;35;-893.7026,761.2133;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;15;-2466.473,87.96867;Inherit;False;1921.259;573.7222;para la nebulosa;21;38;39;40;41;42;43;20;19;18;16;27;28;25;13;23;24;26;12;10;11;9;;1,1,1,1;0;0
Node;AmplifyShaderEditor.WorldPosInputsNode;9;-1318.114,152.5739;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.RegisterLocalVarNode;36;-743.0188,758.5248;Inherit;False;ParallaxOffset;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;38;-2446.186,179.7727;Inherit;False;36;ParallaxOffset;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;10;-1130.49,142.389;Inherit;False;True;True;False;False;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;14;-1246.059,-205.9303;Inherit;False;673.6741;262;para el cielo estrellado, al mover la camara se puede ver distintas partes de la textura;3;5;6;7;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;11;-1086.116,222.4035;Inherit;False;Property;_NebulaTiling;NebulaTiling;2;0;Create;True;0;0;0;False;0;False;0.3;0.3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.ScreenPosInputsNode;5;-1196.059,-155.9303;Float;False;0;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;12;-901.5302,137.9686;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.DynamicAppendNode;39;-2238.686,179.7299;Inherit;False;FLOAT3;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;13;-753.2158,140.8115;Inherit;False;WorldUV;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.TransformDirectionNode;40;-2089.709,185.3111;Inherit;False;Tangent;World;False;Fast;False;1;0;FLOAT3;0,0,0;False;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.ComponentMaskNode;6;-991.8423,-142.2686;Inherit;False;True;True;False;False;1;0;FLOAT4;0,0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;7;-796.3854,-143.8895;Inherit;False;ScreenUV;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;24;-1864.642,502.5442;Inherit;False;Property;_NebulaSpeed;NebulaSpeed;6;0;Create;True;0;0;0;False;0;False;0.15;0.15;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;68;-1608.683,-730.5862;Inherit;False;1539.435;451.5579;estrellas cercanas;11;61;62;58;63;64;65;57;60;66;67;59;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleTimeNode;26;-1868.33,581.7996;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.Vector2Node;23;-1870.03,369.1251;Inherit;False;Property;_NebulaDirection;NebulaDirection;5;0;Create;True;0;0;0;False;0;False;0.1,0.05;0.1,0.05;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.GetLocalVarNode;42;-1851.122,292.5908;Inherit;False;13;WorldUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;41;-1855.122,198.5902;Inherit;False;True;True;False;True;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.WireNode;28;-1607.591,580.2087;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;43;-1632.48,276.211;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;25;-1645.892,383.7859;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;59;-1498.84,-395.0283;Inherit;False;Property;_NearStarsParallax;NearStarsParallax;12;0;Create;True;0;0;0;False;0;False;2;2;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;63;-1537.136,-507.8163;Inherit;False;36;ParallaxOffset;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;58;-1558.683,-590.8336;Inherit;False;Property;_NearStarsTiling;NearStarsTiling;11;0;Create;True;0;0;0;False;0;False;0;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;61;-1536.343,-679.5862;Inherit;False;7;ScreenUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;53;-376.6993,618.4663;Inherit;False;1118.766;466.9449;para hacer el portal mas circular;9;52;51;49;48;50;47;2;46;45;;1,1,1,1;0;0
Node;AmplifyShaderEditor.PannerNode;27;-1461.446,410.3343;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0,0;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;64;-1236.157,-496.0718;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;62;-1343.344,-680.5862;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;65;-1094.013,-655.3998;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;18;-1154.889,563.6752;Inherit;False;Property;_NebulaIntensity;NebulaIntensity;4;0;Create;True;0;0;0;False;0;False;0.5;0.5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;2;-326.6993,668.4663;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.Vector2Node;45;-283.8915,814.2753;Inherit;False;Constant;_Vector0;Vector 0;8;0;Create;True;0;0;0;False;0;False;0.5,0.5;0,0;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.SamplerNode;16;-1251.579,371.6988;Inherit;True;Property;_NebulaTexture;NebulaTexture;3;0;Create;True;0;0;0;False;0;False;-1;None;4e9a195df44181a428ee06425f1f7d12;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;19;-916.8209,407.7444;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;60;-883.8051,-464.5504;Inherit;False;Property;_NearStarsIntensity;NearStarsIntensity;13;0;Create;True;0;0;0;False;0;False;0.8;0.8;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;57;-955.2676,-659.3578;Inherit;True;Property;_NearStarsTexture;NearStarsTexture;10;0;Create;True;0;0;0;False;0;False;-1;None;43108e619205c004c8ddbea25c1cfd81;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;3;-340.3684,274.0141;Inherit;False;Property;_StarfieldTiling;StarfieldTiling;1;0;Create;True;0;0;0;False;0;False;0;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;46;-48.48938,833.3265;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;8;-342.2054,160.8979;Inherit;False;7;ScreenUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;20;-749.0176,400.5577;Inherit;False;NebulaLayer;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;49;-58.58557,1005.664;Inherit;False;Property;_PortalOuterRadius;PortalOuterRadius;9;0;Create;True;0;0;0;False;0;False;0.35;0.55;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;48;-55.58557,933.6642;Inherit;False;Property;_PortalInnerRadius;PortalInnerRadius;8;0;Create;True;0;0;0;False;0;False;0.35;0.35;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;4;-126.3684,171.0141;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.LengthOpNode;47;90.41443,841.6642;Inherit;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;66;-573.8544,-592.9182;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;1;14.63159,165.0141;Inherit;True;Property;_StarfieldTexture;StarfieldTexture;0;0;Create;True;0;0;0;False;0;False;-1;None;6623110fa57ab0a4d9086ad22a4a008f;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;67;-294.2484,-527.3126;Inherit;False;NearStarsLayer;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SmoothstepOpNode;50;229.4144,832.6642;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;22;161.1543,366.0633;Inherit;False;20;NebulaLayer;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;70;404.1652,367.4287;Inherit;False;67;NearStarsLayer;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.OneMinusNode;51;391.4144,841.6642;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;21;435.6719,202.6367;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleAddOpNode;69;624.4419,198.7755;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;52;547.4144,848.6642;Inherit;False;PortalMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ComponentMaskNode;55;771.7305,195.9842;Inherit;False;True;True;True;False;1;0;COLOR;0,0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.GetLocalVarNode;54;781.1241,392.1336;Inherit;False;52;PortalMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;56;969.3715,214.7516;Inherit;False;FLOAT4;4;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;0;1133.148,216.092;Float;False;True;-1;2;ASEMaterialInspector;100;1;SH_SpacePortal;0770190933193b94aaa3065e307002fa;True;Unlit;0;0;Unlit;2;True;True;2;5;False;-1;10;False;-1;0;1;False;-1;0;False;-1;True;0;False;-1;0;False;-1;False;False;False;False;False;False;False;False;False;True;0;False;-1;True;True;2;False;-1;False;True;True;True;True;True;0;False;-1;False;False;False;False;False;False;False;True;False;255;False;-1;255;False;-1;255;False;-1;7;False;-1;1;False;-1;1;False;-1;1;False;-1;7;False;-1;1;False;-1;1;False;-1;1;False;-1;True;True;2;False;-1;True;3;False;-1;True;True;0;False;-1;0;False;-1;True;2;RenderType=Transparent=RenderType;=;True;2;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;1;LightMode=ForwardBase;False;0;;0;0;Standard;1;Vertex Position,InvertActionOnDeselection;1;0;1;True;False;;False;0
WireConnection;31;0;29;0
WireConnection;32;0;31;0
WireConnection;30;0;29;0
WireConnection;33;0;30;0
WireConnection;33;1;32;0
WireConnection;35;0;33;0
WireConnection;35;1;34;0
WireConnection;36;0;35;0
WireConnection;10;0;9;0
WireConnection;12;0;10;0
WireConnection;12;1;11;0
WireConnection;39;0;38;0
WireConnection;13;0;12;0
WireConnection;40;0;39;0
WireConnection;6;0;5;0
WireConnection;7;0;6;0
WireConnection;41;0;40;0
WireConnection;28;0;26;0
WireConnection;43;0;41;0
WireConnection;43;1;42;0
WireConnection;25;0;23;0
WireConnection;25;1;24;0
WireConnection;27;0;43;0
WireConnection;27;2;25;0
WireConnection;27;1;28;0
WireConnection;64;0;63;0
WireConnection;64;1;59;0
WireConnection;62;0;61;0
WireConnection;62;1;58;0
WireConnection;65;0;62;0
WireConnection;65;1;64;0
WireConnection;16;1;27;0
WireConnection;19;0;16;0
WireConnection;19;1;18;0
WireConnection;57;1;65;0
WireConnection;46;0;2;0
WireConnection;46;1;45;0
WireConnection;20;0;19;0
WireConnection;4;0;8;0
WireConnection;4;1;3;0
WireConnection;47;0;46;0
WireConnection;66;0;57;0
WireConnection;66;1;60;0
WireConnection;1;1;4;0
WireConnection;67;0;66;0
WireConnection;50;0;47;0
WireConnection;50;1;48;0
WireConnection;50;2;49;0
WireConnection;51;0;50;0
WireConnection;21;0;1;0
WireConnection;21;1;22;0
WireConnection;69;0;21;0
WireConnection;69;1;70;0
WireConnection;52;0;51;0
WireConnection;55;0;69;0
WireConnection;56;0;55;0
WireConnection;56;3;54;0
WireConnection;0;0;56;0
ASEEND*/
//CHKSM=A7CDBBA3AE8B2CF831AD47623A55DE6A6B999874