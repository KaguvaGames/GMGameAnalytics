// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum GameAnalyticsAdType
{
    Video((int)1),
    RewardedVideo((int)2),
    Playable((int)3),
    Interstitial((int)4),
    OfferWall((int)5),
    Banner((int)6),
    AppOpen((int)7);

    private final int value;
    private GameAnalyticsAdType(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static GameAnalyticsAdType from(int v)
    {
        switch (v)
        {
            case 1:
                return GameAnalyticsAdType.Video;
            case 2:
                return GameAnalyticsAdType.RewardedVideo;
            case 3:
                return GameAnalyticsAdType.Playable;
            case 4:
                return GameAnalyticsAdType.Interstitial;
            case 5:
                return GameAnalyticsAdType.OfferWall;
            case 6:
                return GameAnalyticsAdType.Banner;
            case 7:
                return GameAnalyticsAdType.AppOpen;
            default:
                return null;
        }
    }
}