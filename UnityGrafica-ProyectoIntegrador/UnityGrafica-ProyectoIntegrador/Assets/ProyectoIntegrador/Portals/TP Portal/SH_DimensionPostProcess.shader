// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "SH_DimensionPostProcess"
{
	Properties
	{
		_MainTex ( "Screen", 2D ) = "black" {}
		_EdgeThickness("EdgeThickness", Float) = 1
		_EdgeIntensity("EdgeIntensity", Float) = 2
		_SobelAmount("SobelAmount", Float) = 1
		_EdgeColor("EdgeColor", Color) = (0,0,0,1)

	}

	SubShader
	{
		LOD 0

		
		
		ZTest Always
		Cull Off
		ZWrite Off

		
		Pass
		{ 
			CGPROGRAM 

			

			#pragma vertex vert_img_custom 
			#pragma fragment frag
			#pragma target 3.0
			#include "UnityCG.cginc"
			#include "UnityShaderVariables.cginc"


			struct appdata_img_custom
			{
				float4 vertex : POSITION;
				half2 texcoord : TEXCOORD0;
				
			};

			struct v2f_img_custom
			{
				float4 pos : SV_POSITION;
				half2 uv   : TEXCOORD0;
				half2 stereoUV : TEXCOORD2;
		#if UNITY_UV_STARTS_AT_TOP
				half4 uv2 : TEXCOORD1;
				half4 stereoUV2 : TEXCOORD3;
		#endif
				
			};

			uniform sampler2D _MainTex;
			uniform half4 _MainTex_TexelSize;
			uniform half4 _MainTex_ST;
			
			uniform float4 _EdgeColor;
			uniform float _EdgeThickness;
			uniform float _EdgeIntensity;
			uniform float _SobelAmount;
			float Sobel8( sampler2D ScreenTex, float2 UV, float2 TexelSize, float Thickness )
			{
				 float2 d = TexelSize * Thickness;
				float3 weights = float3(0.299, 0.587, 0.114);
				float tl = dot(tex2D(ScreenTex, UV + d * float2(-1, 1)).rgb, weights);
				float t  = dot(tex2D(ScreenTex, UV + d * float2( 0, 1)).rgb, weights);
				float tr = dot(tex2D(ScreenTex, UV + d * float2( 1, 1)).rgb, weights);
				float l  = dot(tex2D(ScreenTex, UV + d * float2(-1, 0)).rgb, weights);
				float r  = dot(tex2D(ScreenTex, UV + d * float2( 1, 0)).rgb, weights);
				float bl = dot(tex2D(ScreenTex, UV + d * float2(-1,-1)).rgb, weights);
				float b  = dot(tex2D(ScreenTex, UV + d * float2( 0,-1)).rgb, weights);
				float br = dot(tex2D(ScreenTex, UV + d * float2( 1,-1)).rgb, weights);
				float gx = -tl - 2.0*l - bl + tr + 2.0*r + br;
				float gy = tl + 2.0*t + tr - bl - 2.0*b - br;
				return sqrt(gx * gx + gy * gy);
			}
			


			v2f_img_custom vert_img_custom ( appdata_img_custom v  )
			{
				v2f_img_custom o;
				
				o.pos = UnityObjectToClipPos( v.vertex );
				o.uv = float4( v.texcoord.xy, 1, 1 );

				#if UNITY_UV_STARTS_AT_TOP
					o.uv2 = float4( v.texcoord.xy, 1, 1 );
					o.stereoUV2 = UnityStereoScreenSpaceUVAdjust ( o.uv2, _MainTex_ST );

					if ( _MainTex_TexelSize.y < 0.0 )
						o.uv.y = 1.0 - o.uv.y;
				#endif
				o.stereoUV = UnityStereoScreenSpaceUVAdjust ( o.uv, _MainTex_ST );
				return o;
			}

			half4 frag ( v2f_img_custom i ) : SV_Target
			{
				#ifdef UNITY_UV_STARTS_AT_TOP
					half2 uv = i.uv2;
					half2 stereoUV = i.stereoUV2;
				#else
					half2 uv = i.uv;
					half2 stereoUV = i.stereoUV;
				#endif	
				
				half4 finalColor;

				// ase common template code
				float2 texCoord9 = i.uv.xy * float2( 1,1 ) + float2( 0,0 );
				float grayscale3 = Luminance(tex2D( _MainTex, texCoord9 ).rgb);
				float4 temp_cast_1 = (grayscale3).xxxx;
				sampler2D ScreenTex8 = _MainTex;
				float2 UV8 = texCoord9;
				float2 TexelSize8 = ( float2( 1,1 ) / (_ScreenParams).xy );
				float Thickness8 = _EdgeThickness;
				float localSobel8 = Sobel8( ScreenTex8 , UV8 , TexelSize8 , Thickness8 );
				float4 lerpResult18 = lerp( temp_cast_1 , _EdgeColor , ( saturate( ( localSobel8 * _EdgeIntensity ) ) * _SobelAmount ));
				

				finalColor = lerpResult18;

				return finalColor;
			} 
			ENDCG 
		}
	}
	CustomEditor "ASEMaterialInspector"
	
	
}
/*ASEBEGIN
Version=18900
598;73;879;393;1091.968;218.4435;2.673969;True;False
Node;AmplifyShaderEditor.ScreenParams;13;-1111.894,436.3319;Inherit;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ComponentMaskNode;14;-924.2928,438.2698;Inherit;False;True;True;False;False;1;0;FLOAT4;0,0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.Vector2Node;16;-778.1133,304.9131;Inherit;False;Constant;_Vector0;Vector 0;4;0;Create;True;0;0;0;False;0;False;1,1;0,0;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.TemplateShaderPropertyNode;1;-531.6371,1.973671;Inherit;False;0;0;_MainTex;Shader;False;0;5;SAMPLER2D;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.TextureCoordinatesNode;9;-511.1707,323.9019;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;4;-456.5298,556.2637;Inherit;False;Property;_EdgeThickness;EdgeThickness;0;0;Create;True;0;0;0;False;0;False;1;1;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;15;-587.0543,476.7383;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CustomExpressionNode;8;-73.65348,325.6345;Float;False; float2 d = TexelSize * Thickness@$$float3 weights = float3(0.299, 0.587, 0.114)@$$float tl = dot(tex2D(ScreenTex, UV + d * float2(-1, 1)).rgb, weights)@$float t  = dot(tex2D(ScreenTex, UV + d * float2( 0, 1)).rgb, weights)@$float tr = dot(tex2D(ScreenTex, UV + d * float2( 1, 1)).rgb, weights)@$$float l  = dot(tex2D(ScreenTex, UV + d * float2(-1, 0)).rgb, weights)@$float r  = dot(tex2D(ScreenTex, UV + d * float2( 1, 0)).rgb, weights)@$$float bl = dot(tex2D(ScreenTex, UV + d * float2(-1,-1)).rgb, weights)@$float b  = dot(tex2D(ScreenTex, UV + d * float2( 0,-1)).rgb, weights)@$float br = dot(tex2D(ScreenTex, UV + d * float2( 1,-1)).rgb, weights)@$$float gx = -tl - 2.0*l - bl + tr + 2.0*r + br@$float gy = tl + 2.0*t + tr - bl - 2.0*b - br@$return sqrt(gx * gx + gy * gy)@;1;False;4;False;ScreenTex;SAMPLER2D;;In;;Inherit;False;False;UV;FLOAT2;0,0;In;;Inherit;False;False;TexelSize;FLOAT2;0,0;In;;Inherit;False;False;Thickness;FLOAT;0;In;;Inherit;False;Sobel;True;False;0;4;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT2;0,0;False;3;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;5;-44.30609,471.3514;Inherit;False;Property;_EdgeIntensity;EdgeIntensity;1;0;Create;True;0;0;0;False;0;False;2;1.5;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;11;188.6905,371.8135;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;2;-88.5,26;Inherit;True;Property;_TextureSample0;Texture Sample 0;0;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SaturateNode;12;354.1935,381.1727;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;6;235.9471,513.5173;Inherit;False;Property;_SobelAmount;SobelAmount;2;0;Create;True;0;0;0;False;0;False;1;0.8;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;17;582.1951,413.2818;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TFHCGrayscale;3;315.9651,119.2832;Inherit;False;0;1;0;FLOAT3;0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;7;327.6013,-73.95498;Inherit;False;Property;_EdgeColor;EdgeColor;3;0;Create;True;0;0;0;False;0;False;0,0,0,1;0.2830189,0.2790139,0.2790139,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.LerpOp;18;763.8132,101.7145;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;0;978.327,103.061;Float;False;True;-1;2;ASEMaterialInspector;0;2;SH_DimensionPostProcess;c71b220b631b6344493ea3cf87110c93;True;SubShader 0 Pass 0;0;0;SubShader 0 Pass 0;1;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;True;7;False;-1;False;True;0;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;0;;0;0;Standard;0;0;1;True;False;;False;0
WireConnection;14;0;13;0
WireConnection;15;0;16;0
WireConnection;15;1;14;0
WireConnection;8;0;1;0
WireConnection;8;1;9;0
WireConnection;8;2;15;0
WireConnection;8;3;4;0
WireConnection;11;0;8;0
WireConnection;11;1;5;0
WireConnection;2;0;1;0
WireConnection;2;1;9;0
WireConnection;12;0;11;0
WireConnection;17;0;12;0
WireConnection;17;1;6;0
WireConnection;3;0;2;0
WireConnection;18;0;3;0
WireConnection;18;1;7;0
WireConnection;18;2;17;0
WireConnection;0;0;18;0
ASEEND*/
//CHKSM=4E0AC950C7C57BDB277EDC7C1F19F913D5F84B2E