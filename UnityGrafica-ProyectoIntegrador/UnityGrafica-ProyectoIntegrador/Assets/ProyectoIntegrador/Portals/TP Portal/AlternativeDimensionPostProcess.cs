using UnityEngine;

[RequireComponent(typeof(Camera))]
public class AlternativeDimensionPostProcess : MonoBehaviour
{
    [SerializeField] private Material postProcessMaterial;

    private void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        if (postProcessMaterial != null)
        {
            Graphics.Blit(source, destination, postProcessMaterial);
        }
        else
        {
            Graphics.Blit(source, destination);
        }
    }
}

