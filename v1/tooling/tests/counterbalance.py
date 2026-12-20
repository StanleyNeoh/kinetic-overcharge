"""Allow explicit reversed pilot ordering without changing existing campaign manifests."""
import campaign

if __name__ == "__main__":
    campaign.PAIRS = [f"{a}:{b}" for a in campaign.ROLES for b in campaign.ROLES]
    campaign.main()
